// Package export renders a job's diary to PDF (increment 1.11, A11): every
// day, the times verified by the server, photos, diary entries and
// transcripts, for the warranty, the insurer or the sale of the flat.
package export

import (
	"bytes"
	"context"
	"embed"
	"encoding/json"
	"errors"
	"fmt"
	"image"
	"image/jpeg"
	"os"
	"os/exec"
	"path/filepath"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/lioilsources/ol1n_platform_kit/storage"
	"github.com/lioilsources/ol1n_platform_kit/tenancy"
	"golang.org/x/image/draw"

	"github.com/lioilsources/megajob/services/api/internal/app"
	"github.com/lioilsources/megajob/services/api/internal/apperr"
	"github.com/lioilsources/megajob/services/api/internal/db"
	"github.com/lioilsources/megajob/services/api/internal/messages"
	"github.com/lioilsources/megajob/services/api/internal/photoclean"
	"github.com/lioilsources/megajob/services/api/internal/workspaces"
)

//go:embed diary.typ
var templates embed.FS

// ErrNoTypst means the PDF renderer is not installed.
var ErrNoTypst = errors.New("typst binary not found")

// photoSide is the longest side of a photo in the PDF.
const photoSide = 1280

// Prague is where the jobs are; times in the document are Prague times.
var Prague = func() *time.Location {
	l, err := time.LoadLocation("Europe/Prague")
	if err != nil {
		panic(err)
	}
	return l
}()

// Service builds and renders diary exports.
type Service struct {
	Pool *pgxpool.Pool
	Blob storage.Blob
	Now  func() time.Time
	// Typst is the typst binary; default "typst".
	Typst string
}

// Photo is a photo in the document; File is its name next to the template.
type Photo struct {
	File  string `json:"file"`
	Label string `json:"label"`
	Time  string `json:"time"`
	key   string
}

// Shift is one shift of a day.
type Shift struct {
	Member      string   `json:"member"`
	Node        string   `json:"node"`
	Window      string   `json:"window"`
	CheckIn     string   `json:"check_in"`
	CheckOut    string   `json:"check_out"`
	Unverified  bool     `json:"unverified"`
	Percent     *int     `json:"percent"`
	Note        string   `json:"note"`
	Material    string   `json:"material"`
	Tasks       []string `json:"tasks"`
	Transcripts []string `json:"transcripts"`
	Closed      bool     `json:"closed"`
	Photos      []Photo  `json:"photos"`
}

// Day is a day of the diary.
type Day struct {
	Date   string  `json:"date"`
	Shifts []Shift `json:"shifts"`
}

// Doc is everything the template prints.
type Doc struct {
	Lang      string            `json:"lang"`
	Labels    map[string]string `json:"labels"`
	Title     string            `json:"title"`
	Address   string            `json:"address"`
	Generated string            `json:"generated"`
	Days      []Day             `json:"days"`
}

// date formats a day the way the locale writes it.
func date(d time.Time, lang string) string {
	switch lang {
	case "en":
		return d.Format("2 January 2006")
	case "uk":
		return d.Format("02.01.2006")
	default:
		return d.Format("2. 1. 2006")
	}
}

func clock(t *time.Time) string {
	if t == nil {
		return ""
	}
	return t.In(Prague).Format("15:04")
}

// ForMember builds the document for a member of the job's workspace.
func (s *Service) ForMember(ctx context.Context, userID, orgID, projectID uuid.UUID, lang string) (Doc, error) {
	err := app.RLS.AsUser(ctx, s.Pool, userID, func(tx pgx.Tx) error {
		q := db.New(tx)
		if _, err := workspaces.MemberRole(ctx, q, orgID); err != nil {
			return err
		}
		if _, err := q.GetProject(ctx, db.GetProjectParams{OrgID: orgID, ID: projectID}); errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		} else if err != nil {
			return fmt.Errorf("project: %w", err)
		}
		return nil
	})
	if err != nil {
		return Doc{}, err
	}
	return s.build(ctx, projectID, lang)
}

// ForContact builds the document for a customer contact of the job.
func (s *Service) ForContact(ctx context.Context, userID, projectID uuid.UUID, lang string) (Doc, error) {
	err := tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		_, err := db.New(tx).ContactOf(ctx, db.ContactOfParams{ProjectID: projectID, UserID: userID})
		if errors.Is(err, pgx.ErrNoRows) {
			return apperr.NotFound
		}
		return err
	})
	if err != nil {
		return Doc{}, err
	}
	return s.build(ctx, projectID, lang)
}

func (s *Service) build(ctx context.Context, projectID uuid.UUID, lang string) (Doc, error) {
	lang = messages.Locale(lang)
	labels, err := messages.PDFLabels(lang)
	if err != nil {
		return Doc{}, err
	}
	doc := Doc{Lang: lang, Labels: labels, Days: []Day{}}
	kinds := map[string]string{"before": labels["photo_before"], "after": labels["photo_after"],
		"problem": labels["photo_problem"], "other": labels["photo_other"]}
	err = tenancy.InTx(ctx, s.Pool, func(tx pgx.Tx) error {
		q := db.New(tx)
		p, err := q.ExportProject(ctx, projectID)
		if err != nil {
			return fmt.Errorf("project: %w", err)
		}
		doc.Title, doc.Address = p.Title, p.AddressText
		now := s.Now()
		doc.Generated = date(now.In(Prague), lang) + " " + clock(&now)
		rows, err := q.ExportShifts(ctx, projectID)
		if err != nil {
			return fmt.Errorf("shifts: %w", err)
		}
		ids := make([]uuid.UUID, 0, len(rows))
		where := map[uuid.UUID][2]int{}
		for _, r := range rows {
			x := Shift{Member: r.MemberName, Window: r.WindowStart + "–" + r.WindowEnd, CheckIn: clock(r.CheckInAt),
				CheckOut: clock(r.CheckOutAt), Unverified: r.CheckInVerified != nil && !*r.CheckInVerified,
				Note: r.Note, Material: r.Material, Closed: r.ClosedAt != nil, Tasks: []string{}, Transcripts: []string{},
				Photos: []Photo{}}
			if r.NodeTitle != nil {
				x.Node = *r.NodeTitle
			}
			if r.PercentDone != nil {
				v := int(*r.PercentDone)
				x.Percent = &v
			}
			if err := json.Unmarshal(r.TasksDone, &x.Tasks); err != nil {
				return fmt.Errorf("tasks: %w", err)
			}
			d := date(r.PlannedDate, lang)
			if n := len(doc.Days); n == 0 || doc.Days[n-1].Date != d {
				doc.Days = append(doc.Days, Day{Date: d})
			}
			day := len(doc.Days) - 1
			doc.Days[day].Shifts = append(doc.Days[day].Shifts, x)
			where[r.ID] = [2]int{day, len(doc.Days[day].Shifts) - 1}
			ids = append(ids, r.ID)
		}
		photos, err := q.ExportPhotos(ctx, ids)
		if err != nil {
			return fmt.Errorf("photos: %w", err)
		}
		for _, ph := range photos {
			w := where[ph.ShiftID]
			sh := &doc.Days[w[0]].Shifts[w[1]]
			sh.Photos = append(sh.Photos, Photo{File: "p-" + ph.ID.String() + ".jpg", Label: kinds[ph.Kind],
				Time: clock(&ph.CapturedAt), key: ph.StorageKey})
		}
		texts, err := q.CustomerTranscripts(ctx, ids)
		if err != nil {
			return fmt.Errorf("transcripts: %w", err)
		}
		for _, t := range texts {
			w := where[t.ShiftID]
			sh := &doc.Days[w[0]].Shifts[w[1]]
			sh.Transcripts = append(sh.Transcripts, t.Transcript)
		}
		return nil
	})
	return doc, err
}

// shrink re-encodes a photo with its longest side at most photoSide, turned
// the way its orientation says: the new file carries no EXIF, so the turn
// has to be in the pixels for the PDF to show the photo as the phone did.
func shrink(b []byte) ([]byte, error) {
	src, err := jpeg.Decode(bytes.NewReader(b))
	if err != nil {
		return nil, fmt.Errorf("decode photo: %w", err)
	}
	r := src.Bounds()
	w, h := r.Dx(), r.Dy()
	if m := max(w, h); m > photoSide {
		w, h = w*photoSide/m, h*photoSide/m
	}
	dst := image.NewRGBA(image.Rect(0, 0, max(w, 1), max(h, 1)))
	draw.ApproxBiLinear.Scale(dst, dst.Bounds(), src, r, draw.Src, nil)
	dst = upright(dst, photoclean.Orientation(b))
	var out bytes.Buffer
	if err := jpeg.Encode(&out, dst, &jpeg.Options{Quality: 80}); err != nil {
		return nil, fmt.Errorf("encode photo: %w", err)
	}
	return out.Bytes(), nil
}

// upright turns and mirrors a picture stored with the EXIF orientation o
// (1 to 8) into the picture a viewer shows.
func upright(src *image.RGBA, o int) *image.RGBA {
	if o < 2 || o > 8 {
		return src
	}
	w, h := src.Bounds().Dx(), src.Bounds().Dy()
	ow, oh := w, h
	if o >= 5 { // the four orientations that swap the sides
		ow, oh = h, w
	}
	dst := image.NewRGBA(image.Rect(0, 0, ow, oh))
	for y := range oh {
		for x := range ow {
			var sx, sy int
			switch o {
			case 2: // mirrored left to right
				sx, sy = w-1-x, y
			case 3: // upside down
				sx, sy = w-1-x, h-1-y
			case 4: // mirrored top to bottom
				sx, sy = x, h-1-y
			case 5: // mirrored along the main diagonal
				sx, sy = y, x
			case 6: // needs a quarter turn clockwise
				sx, sy = y, h-1-x
			case 7: // mirrored along the other diagonal
				sx, sy = w-1-y, h-1-x
			case 8: // needs a quarter turn counter-clockwise
				sx, sy = w-1-y, x
			}
			copy(dst.Pix[dst.PixOffset(x, y):dst.PixOffset(x, y)+4], src.Pix[src.PixOffset(sx, sy):src.PixOffset(sx, sy)+4])
		}
	}
	return dst
}

// Render compiles the document to PDF with the typst CLI and its embedded
// fonts only. The data and the photos go next to the template as files.
func (s *Service) Render(ctx context.Context, doc Doc) ([]byte, error) {
	bin := s.Typst
	if bin == "" {
		bin = "typst"
	}
	if _, err := exec.LookPath(bin); err != nil {
		return nil, ErrNoTypst
	}
	tmp, err := os.MkdirTemp("", "megajob-export-")
	if err != nil {
		return nil, fmt.Errorf("temp dir: %w", err)
	}
	defer os.RemoveAll(tmp)
	tpl, err := templates.ReadFile("diary.typ")
	if err != nil {
		return nil, fmt.Errorf("template: %w", err)
	}
	if err := os.WriteFile(filepath.Join(tmp, "diary.typ"), tpl, 0o600); err != nil {
		return nil, fmt.Errorf("template: %w", err)
	}
	for _, d := range doc.Days {
		for _, sh := range d.Shifts {
			for _, p := range sh.Photos {
				b, err := s.Blob.GetLimited(ctx, p.key, 16<<20)
				if err != nil {
					return nil, fmt.Errorf("read photo: %w", err)
				}
				if b, err = shrink(b); err != nil {
					return nil, err
				}
				if err := os.WriteFile(filepath.Join(tmp, p.File), b, 0o600); err != nil {
					return nil, fmt.Errorf("photo: %w", err)
				}
			}
		}
	}
	raw, err := json.Marshal(doc)
	if err != nil {
		return nil, fmt.Errorf("data: %w", err)
	}
	if err := os.WriteFile(filepath.Join(tmp, "data.json"), raw, 0o600); err != nil {
		return nil, fmt.Errorf("data: %w", err)
	}
	ctx, cancel := context.WithTimeout(ctx, 2*time.Minute)
	defer cancel()
	out := filepath.Join(tmp, "out.pdf")
	cmd := exec.CommandContext(ctx, bin, "compile", "--ignore-system-fonts", "--root", tmp,
		filepath.Join(tmp, "diary.typ"), out)
	if msg, err := cmd.CombinedOutput(); err != nil {
		return nil, fmt.Errorf("typst: %w: %.500s", err, msg)
	}
	return os.ReadFile(out)
}
