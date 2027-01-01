// Package demo creates the sample workspace of the pilot demo: a made-up
// bathroom renovation with a coordinator, five craftsmen, a customer, an
// outline, shifts in every state and a diary with sample photos
// (docs/demo.md).
//
// It goes through the same services as the console and the app, so the demo
// data obeys every rule real data does: invitations, the freeze time, the
// radius check, photo fingerprints, the audit. It only adds, never deletes.
package demo

import (
	"context"
	crand "crypto/rand"
	"encoding/binary"
	"errors"
	"fmt"
	"log/slog"
	"math/rand/v2"
	"regexp"
	"strings"
	"sync"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/audit"
	"github.com/lioilsources/ol1n_platform_kit/notify"
	"github.com/lioilsources/ol1n_platform_kit/storage"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"

	"github.com/lioilsources/megajob/services/api/internal/auth"
	"github.com/lioilsources/megajob/services/api/internal/craft"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/messages"
	"github.com/lioilsources/megajob/services/api/internal/network"
	"github.com/lioilsources/megajob/services/api/internal/outline"
	"github.com/lioilsources/megajob/services/api/internal/projects"
	"github.com/lioilsources/megajob/services/api/internal/shifts"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

// Seeder creates the demo workspace.
type Seeder struct {
	Pool *pgxpool.Pool
	Blob storage.Blob
	Log  *slog.Logger
	// Now is the real clock. The seeder turns its own clock back to write
	// the days already worked, never forward.
	Now func() time.Time

	clock time.Time // zero: Now()
	sms   outbox
	rng   *rand.Rand

	ws       *workspaces.Service
	network  *network.Service
	projects *projects.Service
	outline  *outline.Service
	shifts   *shifts.Service
	craft    *craft.Service
}

// Input says who plays the demo.
type Input struct {
	// Logins are what the people sign in with, an e-mail address or a phone
	// in E.164: the coordinator, the five craftsmen in the order of the
	// scenario, the customer. On a server they are addresses from
	// TEST_LOGINS, or nobody could sign in as them.
	Logins []string
	// Label tells a second demo of the same day apart.
	Label string
}

// Person is one of the people of the demo.
type Person struct {
	Role, Name, Login string
}

// Result is what was created.
type Result struct {
	WorkspaceID uuid.UUID
	Workspace   string
	// Existing: the coordinator already has this workspace; nothing changed.
	Existing bool
	People   []Person
	Shifts   map[string]int // shifts by status
	Photos   int
}

// outbox takes the invitations of the demo: nothing is sent, the seeder
// accepts the invitation itself with the link inside.
type outbox struct {
	mu   sync.Mutex
	last string
}

func (o *outbox) Send(_ context.Context, m notify.Message) error {
	o.mu.Lock()
	defer o.mu.Unlock()
	o.last = m.Text
	return nil
}

var inviteToken = regexp.MustCompile(`/i/([A-Za-z0-9_-]+)`)

func (o *outbox) token() (string, error) {
	o.mu.Lock()
	defer o.mu.Unlock()
	m := inviteToken.FindStringSubmatch(o.last)
	if m == nil {
		return "", errors.New("demo: the invitation has no link")
	}
	return m[1], nil
}

func (s *Seeder) now() time.Time {
	if !s.clock.IsZero() {
		return s.clock
	}
	return s.Now()
}

func (s *Seeder) init() error {
	if s.Now == nil {
		s.Now = time.Now
	}
	if s.Log == nil {
		s.Log = slog.New(slog.DiscardHandler)
	}
	r, err := messages.NewRenderer()
	if err != nil {
		return err
	}
	var seed [16]byte
	if _, err := crand.Read(seed[:]); err != nil {
		return fmt.Errorf("demo: seed: %w", err)
	}
	// A new seed every time: the photos of two demos never match each other.
	s.rng = rand.New(rand.NewPCG(binary.LittleEndian.Uint64(seed[:8]), binary.LittleEndian.Uint64(seed[8:])))
	cfg := workspaces.DefaultConfig
	cfg.PublicURL = "https://demo.invalid"
	s.ws = &workspaces.Service{Pool: s.Pool, Sender: &s.sms, Renderer: r, Now: s.now, Log: s.Log, Cfg: cfg}
	s.network = &network.Service{Pool: s.Pool, Now: s.now}
	s.projects = &projects.Service{Pool: s.Pool, Now: s.now}
	s.outline = &outline.Service{Pool: s.Pool, Now: s.now, Projects: s.projects}
	s.shifts = &shifts.Service{Pool: s.Pool, Now: s.now}
	s.craft = &craft.Service{Pool: s.Pool, Now: s.now, Blob: s.Blob}
	return nil
}

func key() string { return "demo-" + uuid.NewString() }

// demoReason is the reason the audit gives for what only the demo writes.
const demoReason = "demo data"

func ptr[T any](v T) *T { return &v }

// date is a calendar day as the database keeps it.
func date(t time.Time) time.Time {
	return time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, time.UTC)
}

// workday moves n working days from day: the demo job rests on weekends,
// like a real one.
func workday(day time.Time, n int) time.Time {
	step := 1
	if n < 0 {
		step, n = -1, -n
	}
	for n > 0 {
		day = day.AddDate(0, 0, step)
		if wd := day.Weekday(); wd != time.Saturday && wd != time.Sunday {
			n--
		}
	}
	return day
}

// Run creates the demo workspace for the people in in. Running it again on
// the same day with the same label changes nothing.
func (s *Seeder) Run(ctx context.Context, in Input) (Result, error) {
	sc, err := load()
	if err != nil {
		return Result{}, err
	}
	if err := s.init(); err != nil {
		return Result{}, err
	}
	if len(in.Logins) != People {
		return Result{}, fmt.Errorf("demo: %d logins, want %d: the coordinator, %d craftsmen and the customer",
			len(in.Logins), People, Craftsmen)
	}
	cast := make([]auth.Address, People)
	seen := map[string]bool{}
	for i, l := range in.Logins {
		a, ok := login(l)
		if !ok || seen[a.String()] {
			return Result{}, fmt.Errorf("demo: login %d is not an e-mail address or a phone number, or repeats", i+1)
		}
		seen[a.String()], cast[i] = true, a
	}
	real := s.Now()
	today := date(real.In(craft.Prague))
	name := fmt.Sprintf(sc.Workspace, fmt.Sprintf("%d. %d.", today.Day(), int(today.Month())))
	if in.Label != "" {
		name += " " + in.Label
	}
	out := Result{Workspace: name, Shifts: map[string]int{}}

	// People first: the coordinator must exist to own the workspace.
	coord, err := s.person(ctx, cast[0], sc.Coordinator.Name, sc.Coordinator.Locale)
	if err != nil {
		return out, err
	}
	out.People = append(out.People, Person{"coordinator", sc.Coordinator.Name, cast[0].String()})
	mine, err := s.ws.List(ctx, coord)
	if err != nil {
		return out, fmt.Errorf("demo: workspaces: %w", err)
	}
	for _, w := range mine {
		if w.Name == name {
			out.WorkspaceID, out.Existing = w.ID, true
			return out, nil
		}
	}
	w, err := s.ws.Create(ctx, coord, key(), name)
	if err != nil {
		return out, fmt.Errorf("demo: workspace: %w", err)
	}
	out.WorkspaceID = w.ID
	site, err := s.network.CreateSite(ctx, coord, w.ID, key(), network.SiteInput{AddressText: sc.Site.Address,
		Lat: &sc.Site.Lat, Lon: &sc.Site.Lon, GeofenceRadiusM: &sc.Site.RadiusM, AccessNote: sc.Site.AccessNote,
		BuildingNote: sc.Site.BuildingNote})
	if err != nil {
		return out, fmt.Errorf("demo: site: %w", err)
	}
	job, err := s.projects.Create(ctx, coord, w.ID, key(), projects.Input{SiteID: site.ID, Title: sc.Project.Title,
		StartsOn: ptr(workday(today, sc.Project.Starts)), EndsOn: ptr(workday(today, sc.Project.Ends))})
	if err != nil {
		return out, fmt.Errorf("demo: job: %w", err)
	}
	if _, err := s.projects.Update(ctx, coord, w.ID, job.ID, projects.Patch{Status: ptr("active")}); err != nil {
		return out, fmt.Errorf("demo: job status: %w", err)
	}

	// The craftsmen join the way real ones do: invited, they accept.
	crew := map[string]member{}
	for i, c := range sc.Craftsmen {
		who := cast[1+i]
		id, err := s.person(ctx, who, c.Name, c.Locale)
		if err != nil {
			return out, err
		}
		if err := s.invite(ctx, coord, id, w.ID, workspaces.InviteInput{Kind: workspaces.KindProvider, Phone: who.Phone,
			Email: who.Email, Locale: c.Locale}); err != nil {
			return out, fmt.Errorf("demo: invite %s: %w", c.Key, err)
		}
		if err := s.nameCrew(ctx, id, c.Name); err != nil {
			return out, err
		}
		crew[c.Key] = member{user: id, login: who}
		out.People = append(out.People, Person{"craftsman", c.Name, who.String()})
	}
	entries, err := s.network.Network(ctx, coord, w.ID)
	if err != nil {
		return out, fmt.Errorf("demo: network: %w", err)
	}
	for _, c := range sc.Craftsmen {
		m := crew[c.Key]
		for _, e := range entries {
			if (m.login.Email != "" && e.Email == m.login.Email) || (m.login.Phone != "" && e.Phone == m.login.Phone) {
				m.provider = e.ProviderID
			}
		}
		if m.provider == uuid.Nil {
			return out, fmt.Errorf("demo: %s is not in the network", c.Key)
		}
		crew[c.Key] = m
		if _, err := s.network.UpdateEntry(ctx, coord, w.ID, m.provider, network.Patch{PrivateNote: &c.Note,
			PrivateRating: &c.Rating, TradeTags: c.Trades}); err != nil {
			return out, fmt.Errorf("demo: network entry %s: %w", c.Key, err)
		}
	}
	customer := cast[People-1]
	cid, err := s.person(ctx, customer, sc.Customer.Name, sc.Customer.Locale)
	if err != nil {
		return out, err
	}
	if err := s.invite(ctx, coord, cid, w.ID, workspaces.InviteInput{Kind: workspaces.KindCustomer, Phone: customer.Phone,
		Email: customer.Email, Locale: sc.Customer.Locale, ProjectID: &job.ID, ContactRole: sc.Customer.Role}); err != nil {
		return out, fmt.Errorf("demo: invite the customer: %w", err)
	}
	out.People = append(out.People, Person{"customer", sc.Customer.Name, customer.String()})

	nodes := map[string]uuid.UUID{}
	if err := s.nodes(ctx, coord, w.ID, job.ID, nil, sc.Outline, today, nodes); err != nil {
		return out, err
	}

	run := &shiftRun{s: s, coord: coord, org: w.ID, job: job.ID, site: sc.Site, today: today, real: real,
		photos: map[string][]byte{}}
	for _, sh := range sc.Shifts {
		status, err := run.shift(ctx, sh, crew[sh.Craftsman], nodes[sh.Node])
		s.clock = time.Time{}
		if err != nil {
			return out, fmt.Errorf("demo: shift %s: %w", sh.Key, err)
		}
		out.Shifts[status]++
	}
	out.Photos = run.uploaded
	return out, nil
}

type member struct {
	user, provider uuid.UUID
	login          auth.Address
}

// login reads what a person of the demo signs in with: an e-mail address
// (it has an @) or a phone number.
func login(in string) (auth.Address, bool) {
	phone, email := in, ""
	if strings.Contains(in, "@") {
		phone, email = "", in
	}
	a, problem := auth.ParseAddress(phone, email)
	return a, problem == ""
}

// person makes sure the user of the address exists and has a name: the
// demo writes it, as if the person had entered it; a name somebody already
// has stays.
func (s *Seeder) person(ctx context.Context, who auth.Address, name, locale string) (uuid.UUID, error) {
	var id uuid.UUID
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		var err error
		if id, err = auth.EnsureUser(ctx, q, who, messages.Locale(locale)); err != nil {
			return err
		}
		n, err := q.NameUser(ctx, db.NameUserParams{Name: name, ID: id})
		if err != nil || n == 0 {
			return err
		}
		return audit.Record(ctx, tx, audit.Event{Entity: "user", EntityID: &id, Action: "user.name",
			Diff: map[string]any{"reason": demoReason}})
	})
	if err != nil {
		return id, fmt.Errorf("demo: user: %w", err)
	}
	return id, nil
}

// nameCrew gives the craftsman's crew the name the workspace's network
// shows, unless it has one.
func (s *Seeder) nameCrew(ctx context.Context, user uuid.UUID, name string) error {
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		members, err := q.NameCrewMember(ctx, db.NameCrewMemberParams{Name: name, UserID: user})
		if err != nil {
			return err
		}
		crews, err := q.NameCrew(ctx, db.NameCrewParams{Name: name, UserID: user})
		if err != nil || members+crews == 0 {
			return err
		}
		return audit.Record(ctx, tx, audit.Event{Entity: "user", EntityID: &user, Action: "crew.name",
			Diff: map[string]any{"reason": demoReason}})
	})
	if err != nil {
		return fmt.Errorf("demo: crew name: %w", err)
	}
	return nil
}

// invite sends an invitation as the coordinator and accepts it as the
// invited person.
func (s *Seeder) invite(ctx context.Context, coord, invited, org uuid.UUID, in workspaces.InviteInput) error {
	if _, err := s.ws.CreateInvite(ctx, coord, org, key(), in); err != nil {
		return err
	}
	token, err := s.sms.token()
	if err != nil {
		return err
	}
	_, err = s.ws.AcceptInvite(ctx, invited, token)
	return err
}

// nodes creates the outline, parents before children.
func (s *Seeder) nodes(ctx context.Context, coord, org, job uuid.UUID, parent *uuid.UUID, specs []nodeSpec,
	today time.Time, ids map[string]uuid.UUID) error {
	for _, n := range specs {
		node, err := s.outline.Create(ctx, coord, org, job, key(), outline.Input{ParentID: parent, Kind: n.Kind,
			Title: n.Title, TradeTags: n.Trades, PlannedStart: ptr(workday(today, n.Start)),
			PlannedEnd: ptr(workday(today, n.End))})
		if err != nil {
			return fmt.Errorf("demo: outline %s: %w", n.Key, err)
		}
		ids[n.Key] = node.ID
		if n.Status != "" && n.Status != node.Status {
			if _, err := s.outline.Update(ctx, coord, org, job, node.ID, outline.Patch{Status: &n.Status}); err != nil {
				return fmt.Errorf("demo: outline %s: %w", n.Key, err)
			}
		}
		if err := s.nodes(ctx, coord, org, job, &node.ID, n.Children, today, ids); err != nil {
			return err
		}
	}
	return nil
}

// shiftRun writes the shifts of one demo job.
type shiftRun struct {
	s               *Seeder
	coord, org, job uuid.UUID
	site            siteSpec
	today           time.Time         // the day the demo is created, in Prague
	real            time.Time         // the moment it is created
	photos          map[string][]byte // shift key: its last photo after
	uploaded        int
}

// shift offers one shift and plays it as far as the scenario says. It
// returns the status the shift ends in.
func (r *shiftRun) shift(ctx context.Context, sh shiftSpec, m member, node uuid.UUID) (string, error) {
	s := r.s
	day := workday(r.today, sh.Day)
	created, err := s.shifts.Create(ctx, r.coord, r.org, r.job, key(), shifts.Input{NodeID: &node, ProviderID: m.provider,
		PlannedDate: day, WindowStart: sh.From, WindowEnd: sh.To, Kind: sh.Kind, TaskSummary: sh.Summary, Tasks: sh.Tasks})
	if err != nil {
		return "", err
	}
	id := created.ID
	switch sh.State {
	case stateOffered:
		return created.Status, nil
	case stateDeclined:
		got, err := s.craft.Decline(ctx, m.user, id)
		return got.Status, err
	case stateCancelled:
		got, err := s.shifts.Update(ctx, r.coord, r.org, r.job, id, shifts.Patch{Cancel: true, Reason: sh.Reason})
		return got.Status, err
	case stateReleased:
		if _, err := s.craft.Accept(ctx, m.user, id); err != nil {
			return "", err
		}
		got, err := s.craft.Release(ctx, m.user, id, sh.Reason)
		return got.Status, err
	}
	// Taken. A shift of today or before was taken the evening before: by
	// now its window may be over, and nobody takes a shift that has ended.
	// That late it is firm at once (the freeze time has passed).
	if sh.Day <= 0 {
		s.clock = at(day.AddDate(0, 0, -1), "18:00", craft.Prague)
	}
	got, err := s.craft.Accept(ctx, m.user, id)
	if err != nil || sh.State == stateTaken {
		return got.Status, err
	}

	// Worked: each step happens at its time of the day, and only if that
	// time has come. Today's shift stops where the day has got to.
	status := got.Status
	step := func(when time.Time, sent time.Duration, fn func(at time.Time) error) (bool, error) {
		if when.Add(sent).After(r.real) {
			return false, nil
		}
		s.clock = when.Add(sent)
		return true, fn(when)
	}
	arrive, leave := at(day, sh.Arrive, craft.Prague), at(day, sh.Leave, craft.Prague)
	lat, lon := r.site.Lat, r.site.Lon
	if sh.ArriveOffSite {
		lat += 0.02 // some two kilometres away
	}
	ok, err := step(arrive, 20*time.Second, func(t time.Time) error {
		p, err := s.craft.Record(ctx, m.user, id, key(), craft.Capture{Kind: craft.CheckIn, Lat: &lat, Lon: &lon,
			AccuracyM: ptr(12), CapturedAt: t})
		status = p.ShiftStatus
		return err
	})
	if err != nil || !ok {
		return status, err
	}
	photo := func(kind string, i int, base time.Time) (bool, error) {
		return step(base.Add(time.Duration(i)*time.Minute), 15*time.Second, func(t time.Time) error {
			body, err := Photo(s.rng, kind)
			if err != nil {
				return err
			}
			// The scenario's repeated picture: yesterday's "after" comes
			// back as today's "before".
			if kind == "before" && i == 0 && sh.RepeatPhotoFrom != "" {
				body = r.photos[sh.RepeatPhotoFrom]
			}
			if _, err := s.craft.UploadMedia(ctx, m.user, id, key(), craft.Photo{Kind: kind, CapturedAt: t, Body: body}); err != nil {
				return err
			}
			if kind == "after" {
				r.photos[sh.Key] = body
			}
			r.uploaded++
			return nil
		})
	}
	for i := range sh.Before {
		if ok, err := photo("before", i, arrive.Add(3*time.Minute)); err != nil || !ok {
			return status, err
		}
	}
	for i := range sh.After {
		if ok, err := photo("after", i, leave.Add(-15*time.Minute)); err != nil || !ok {
			return status, err
		}
	}
	ok, err = step(leave.Add(-5*time.Minute), 30*time.Second, func(t time.Time) error {
		_, err := s.craft.WriteDiary(ctx, m.user, id, key(), craft.DiaryWrite{PercentDone: &sh.Diary.Percent,
			Note: &sh.Diary.Note, Material: &sh.Diary.Material, TasksDone: sh.Diary.TasksDone, CapturedAt: t, Close: true})
		return err
	})
	if err != nil || !ok {
		return status, err
	}
	sent := 20 * time.Second
	if sh.LeaveSentAfter > 0 {
		sent = time.Duration(sh.LeaveSentAfter) * time.Minute
	}
	lat = r.site.Lat
	_, err = step(leave, sent, func(t time.Time) error {
		p, err := s.craft.Record(ctx, m.user, id, key(), craft.Capture{Kind: craft.CheckOut, Lat: &lat, Lon: &lon,
			AccuracyM: ptr(15), CapturedAt: t})
		status = p.ShiftStatus
		return err
	})
	return status, err
}
