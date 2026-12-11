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
