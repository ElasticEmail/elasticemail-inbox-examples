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
