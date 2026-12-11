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

	inboxID := os.Getenv("INBOX_ID")
	if inboxID == "" {
		log.Fatal("Set INBOX_ID to the inbox to read.")
	}

	cursor := ""
	for {
		req := client.ConversationsAPI.ListConversations(ctx).InboxId(inboxID).Status("open").Limit(50)
		if cursor != "" {
			req = req.Cursor(cursor)
		}
		page, _, err := req.Execute()
		if err != nil {
			log.Fatal(err)
		}
		for _, conversation := range page.Data {
			subject := conversation.GetSubject()
			if subject == "" {
				subject = "(no subject)"
			}
			noun := "messages"
			if conversation.MessageCount == 1 {
				noun = "message"
			}
			fmt.Printf("%s  %s  %d %s\n", conversation.Id, subject, conversation.MessageCount, noun)
		}
		if !page.HasMore {
			break
		}
		cursor = page.GetNextCursor()
	}
}
