// Package transcribe calls an OpenAI-compatible speech-to-text endpoint
// (POST {base}/audio/transcriptions), e.g. the LLM gateway.
package transcribe

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"strings"
	"time"
)

// Client is a speech-to-text client.
type Client struct {
	BaseURL, APIKey, Model string
	Language               string // e.g. "cs"; empty lets the model detect it
	HTTP                   *http.Client
}

// Transcribe sends one recording and returns its text.
func (c *Client) Transcribe(ctx context.Context, audio []byte, contentType string) (string, error) {
	var body bytes.Buffer
	w := multipart.NewWriter(&body)
	fw, err := w.CreateFormFile("file", "note.m4a")
	if err != nil {
		return "", fmt.Errorf("form: %w", err)
	}
	if _, err := fw.Write(audio); err != nil {
		return "", fmt.Errorf("form: %w", err)
	}
	_ = w.WriteField("model", c.Model)
	if c.Language != "" {
		_ = w.WriteField("language", c.Language)
	}
	if err := w.Close(); err != nil {
		return "", fmt.Errorf("form: %w", err)
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, strings.TrimRight(c.BaseURL, "/")+"/audio/transcriptions", &body)
	if err != nil {
		return "", fmt.Errorf("request: %w", err)
	}
	req.Header.Set("Content-Type", w.FormDataContentType())
	if c.APIKey != "" {
		req.Header.Set("Authorization", "Bearer "+c.APIKey)
	}
	hc := c.HTTP
	if hc == nil {
		hc = &http.Client{Timeout: 2 * time.Minute}
	}
	res, err := hc.Do(req)
	if err != nil {
		return "", fmt.Errorf("transcribe: %w", err)
	}
	defer res.Body.Close()
	if res.StatusCode != http.StatusOK {
		return "", fmt.Errorf("transcribe: status %d", res.StatusCode)
	}
	var out struct {
		Text string `json:"text"`
	}
	if err := json.NewDecoder(io.LimitReader(res.Body, 1<<20)).Decode(&out); err != nil {
		return "", fmt.Errorf("transcribe: %w", err)
	}
	return strings.TrimSpace(out.Text), nil
}
