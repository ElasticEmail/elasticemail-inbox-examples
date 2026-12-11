# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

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

	url := os.Getenv("WEBHOOK_URL")
	if url == "" {
		log.Fatal("Set WEBHOOK_URL to your public https endpoint.")
	}

	webhook := inbox.NewCreateWebhookRequest(url, []string{"message.received", "message.failed"})
	webhook.SetDescription("Order desk")
	created, _, err := client.WebhooksAPI.CreateWebhook(ctx).CreateWebhookRequest(*webhook).Execute()
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Webhook %s created.\n", created.Data.Id)
	// Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.go.
	fmt.Printf("Signing secret: %s\n", created.Data.GetSecret())
}
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
go run createWebhook.go
```
