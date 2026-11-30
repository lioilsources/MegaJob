package jobs

import (
	"context"
	"io"
	"log/slog"
	"testing"
	"time"
)

type fakeFreezer struct{ at []time.Time }

func (f *fakeFreezer) FreezeDue(_ context.Context, now time.Time) (int, error) {
	f.at = append(f.at, now)
	return 2, nil
}

func TestFreezeWorkerSweepsAtNow(t *testing.T) {
	now := time.Date(2026, 12, 1, 6, 0, 0, 0, time.UTC)
	f := &fakeFreezer{}
	w := &FreezeWorker{Freezer: f, Now: func() time.Time { return now }, Log: slog.New(slog.NewTextHandler(io.Discard, nil))}
	if err := w.Work(context.Background(), nil); err != nil {
		t.Fatal(err)
	}
	if len(f.at) != 1 || !f.at[0].Equal(now) {
		t.Fatalf("sweeps %v", f.at)
	}
	if (FreezeArgs{}).Kind() != "shift_freeze" {
		t.Fatal("kind")
	}
}
