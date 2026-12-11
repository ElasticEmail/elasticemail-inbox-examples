# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```go
//go:build ignore

package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"strings"
	"time"

	inbox "github.com/ElasticEmail/elasticemail-inbox-go"
)

func main() {
	apiKey := os.Getenv("INBOX_API_KEY")
	if apiKey == "" {
		log.Fatal("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
	}
	ctx := context.WithValue(context.Background(), inbox.ContextAccessToken, apiKey)
	client := inbox.NewAPIClient(inbox.NewConfiguration())

	conversationID := os.Getenv("CONVERSATION_ID")
	if conversationID == "" {
		log.Fatal("Set CONVERSATION_ID to the conversation to read.")
	}

	page, _, err := client.MessagesAPI.ListConversationMessages(ctx, conversationID).Limit(100).Execute()
	if err != nil {
		log.Fatal(err)
	}

	var attachmentMessageID string
	var attachment *inbox.AttachmentMeta
	for _, message := range page.Data {
		fmt.Printf("[%s] %s from %s: %s\n", message.CreatedAt.Format(time.RFC3339), message.Direction,
			message.GetFrom(), message.GetSubject())
		text := []rune(strings.TrimSpace(message.GetText()))
		if len(text) > 200 {
			text = text[:200]
		}
		fmt.Println(string(text))
		if attachment == nil && len(message.Attachments) > 0 {
			attachmentMessageID = message.Id
			attachment = &message.Attachments[0]
		}
	}

	if attachment != nil {
		download, _, err := client.MessagesAPI.GetMessageAttachment(ctx, attachmentMessageID, attachment.Id).Execute()
		if err != nil {
			log.Fatal(err)
		}
		fmt.Printf("Download %s before %s: %s\n", download.Data.GetFilename(),
			download.Data.ExpiresAt.Format(time.RFC3339), download.Data.DownloadUrl)
	}
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
go run readConversation.go
```
