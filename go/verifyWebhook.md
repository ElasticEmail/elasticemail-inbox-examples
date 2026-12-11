# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```go
//go:build ignore

package main

import (
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"sync"

	inbox "github.com/ElasticEmail/elasticemail-inbox-go"
)

func main() {
	secret := os.Getenv("INBOX_WEBHOOK_SECRET")
	if secret == "" {
		log.Fatal("Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.")
	}

	var mu sync.Mutex
	seenIDs := map[string]bool{} // use a database in production: deliveries can repeat

	http.HandleFunc("POST /", func(w http.ResponseWriter, r *http.Request) {
		rawBody, err := io.ReadAll(http.MaxBytesReader(w, r.Body, 1<<20))
		if err != nil {
			w.WriteHeader(http.StatusBadRequest)
			return
		}
		if !inbox.VerifyWebhook(secret, r.Header, rawBody) {
			w.WriteHeader(http.StatusUnauthorized)
			return
		}

		var event struct {
			ID      string  `json:"id"`
			Type    string  `json:"type"`
			InboxID *string `json:"inbox_id"`
		}
		if err := json.Unmarshal(rawBody, &event); err != nil {
			w.WriteHeader(http.StatusBadRequest)
			return
		}
		mu.Lock()
		first := !seenIDs[event.ID]
		seenIDs[event.ID] = true
		mu.Unlock()
		if first {
			inboxID := "none"
			if event.InboxID != nil {
				inboxID = *event.InboxID
			}
			fmt.Printf("%s for inbox %s\n", event.Type, inboxID)
		}

		w.WriteHeader(http.StatusNoContent)
	})
	log.Fatal(http.ListenAndServe(":8080", nil))
}
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
go run verifyWebhook.go
```
