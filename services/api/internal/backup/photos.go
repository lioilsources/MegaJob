package backup

import (
	"context"
	"errors"
	"fmt"

	"github.com/lioilsources/ol1n_platform_kit/storage"

	"github.com/lioilsources/megajob/services/api/internal/photoclean"
)

// PhotoAudit counts the stored photos that still carry what a camera wrote
// into them. Photos are cleaned on upload; one stored before that, or put
// into the store by other means, shows here (docs/deploy.md, Fotky bez
// metadat).
type PhotoAudit struct {
	Photos       int
	WithMetadata int      // would change if cleaned
	Unreadable   int      // not a JPEG the cleaner understands
	Missing      int      // in the database, not in the store
	Keys         []string // the keys of the photos with metadata and of the unreadable ones
}

// Photos reads every photo the database knows and says how many hold
// metadata. It changes nothing, in the database or in the store.
func (c Config) Photos(ctx context.Context) (PhotoAudit, error) {
	conn, err := c.connect(ctx, "")
	if err != nil {
		return PhotoAudit{}, err
	}
	defer conn.Close(ctx)
	all, err := listObjects(ctx, conn)
	if err != nil {
		return PhotoAudit{}, err
	}
	return auditPhotos(ctx, c.Blob, all)
}

func auditPhotos(ctx context.Context, blob storage.Blob, all []object) (PhotoAudit, error) {
	var a PhotoAudit
	for _, o := range all {
		if o.ContentType != "image/jpeg" {
			continue
		}
		a.Photos++
		b, err := blob.Get(ctx, o.Key)
		if errors.Is(err, storage.ErrNotFound) {
			a.Missing++
			continue
		} else if err != nil {
			return a, fmt.Errorf("backup: object %s: %w", o.Key, err)
		}
		extras, err := photoclean.Extras(b)
		switch {
		case err != nil:
			a.Unreadable++
			a.Keys = append(a.Keys, o.Key)
		case len(extras) > 0:
			a.WithMetadata++
			a.Keys = append(a.Keys, o.Key)
		}
	}
	return a, nil
}
