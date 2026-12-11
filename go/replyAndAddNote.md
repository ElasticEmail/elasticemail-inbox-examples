# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:write` scope |
| `MESSAGE_ID` | the message to reply to |
| `CONVERSATION_ID` | its conversation, for the note |

## Code

```go
//go:build ignore

package main

import (
	"context"
	"fmt"
	"log"
	"os"

	inbox "github.com/ElasticEmail/elasticemail-inbox-go"
)

func main() {
	apiKey := os.Getenv("INBOX_API_KEY")
	if apiKey == "" {
		log.Fatal("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
	}
	ctx := context.WithValue(context.Background(), inbox.ContextAccessToken, apiKey)
	client := inbox.NewAPIClient(inbox.NewConfiguration())

	messageID := os.Getenv("MESSAGE_ID")
	conversationID := os.Getenv("CONVERSATION_ID")
	if messageID == "" || conversationID == "" {
		log.Fatal("Set MESSAGE_ID to the message to reply to and CONVERSATION_ID to its conversation.")
	}

	reply := inbox.NewReplyToMessageRequest()
	reply.SetText("Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.")
	replied, _, err := client.MessagesAPI.ReplyToMessage(ctx, messageID).ReplyToMessageRequest(*reply).Execute()
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Replied: %s\n", replied.Data.Id)

	note := inbox.NewAddNoteRequest()
	note.SetText("Refund issued in Stripe, ticket can close.")
	added, _, err := client.MessagesAPI.AddNote(ctx, conversationID).AddNoteRequest(*note).Execute()
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Note added: %s\n", added.Data.Id)
}
```

## Run

```bash
export INBOX_API_KEY=...
export MESSAGE_ID=...
export CONVERSATION_ID=...
go run replyAndAddNote.go
```
