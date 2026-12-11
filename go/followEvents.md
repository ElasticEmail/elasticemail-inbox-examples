# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `events:subscribe` scope |
| `CONSUMER` | a name for this reader's checkpoint |

## Code

```go
//go:build ignore

package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"os"

	inbox "github.com/ElasticEmail/elasticemail-inbox-go"
)

// Every event type (MessageReceivedEvent, ConversationAssignedEvent, ...) has these getters.
type eventHeader interface {
	GetId() string
	GetType() string
	GetCreatedAt() string
}

func main() {
	apiKey := os.Getenv("INBOX_API_KEY")
	if apiKey == "" {
		log.Fatal("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
	}
	ctx := context.WithValue(context.Background(), inbox.ContextAccessToken, apiKey)
	client := inbox.NewAPIClient(inbox.NewConfiguration())

	consumer := os.Getenv("CONSUMER")
	if consumer == "" {
		consumer = "example-reader"
	}

	after := ""
	checkpoint, httpRes, err := client.EventsAPI.GetEventCheckpoint(ctx, consumer).Execute()
	switch {
	case err == nil:
		after = checkpoint.Data.Cursor
	case httpRes != nil && httpRes.StatusCode == http.StatusNotFound:
		// first run: start at the oldest event still kept (30 days)
	default:
		log.Fatal(err)
	}

	for {
		// Holds up to 30 seconds when there is nothing new.
		req := client.EventsAPI.ListEvents(ctx).Limit(100).Wait(30)
		if after != "" {
			req = req.After(after)
		}
		page, _, err := req.Execute()
		if err != nil {
			log.Fatal(err)
		}
		for _, event := range page.Data {
			if e, ok := event.GetActualInstance().(eventHeader); ok {
				fmt.Printf("%s  %s  %s\n", e.GetCreatedAt(), e.GetType(), e.GetId())
			}
		}
		if next := page.GetNextCursor(); next != "" {
			after = next
			_, _, err := client.EventsAPI.PutEventCheckpoint(ctx, consumer).
				PutEventCheckpointRequest(*inbox.NewPutEventCheckpointRequest(after)).
				Execute()
			if err != nil {
				log.Fatal(err)
			}
		}
	}
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONSUMER=...
go run followEvents.go
```
