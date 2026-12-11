# List inboxes

Prints every inbox the key can see, with its id and address. The other examples need one of these ids.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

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

	inboxes, _, err := client.InboxesAPI.ListInboxes(ctx).Limit(100).Execute()
	if err != nil {
		log.Fatal(err)
	}
	for _, box := range inboxes.Data {
		name := box.GetDisplayName()
		if name == "" {
			name = "no name"
		}
		fmt.Printf("%s  %s  (%s)\n", box.Id, box.EmailAddress, name)
	}
}
```

## Run

```bash
export INBOX_API_KEY=...
go run listInboxes.go
```
