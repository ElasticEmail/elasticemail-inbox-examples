//go:build ignore

package main

import (
	"context"
	"fmt"
	"log"
	"os"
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

	query := os.Getenv("QUERY")
	if query == "" {
		log.Fatal("Set QUERY to what to search for.")
	}

	search := inbox.NewSearchMessagesRequest(query)
	search.SetLimit(20)
	results, _, err := client.SearchAPI.SearchMessages(ctx).SearchMessagesRequest(*search).Execute()
	if err != nil {
		log.Fatal(err)
	}
	for _, hit := range results.Data {
		subject := hit.GetSubject()
		if subject == "" {
			subject = "(no subject)"
		}
		fmt.Printf("%s  %s  conversation %s\n", hit.CreatedAt.Format(time.RFC3339), subject, hit.ConversationId)
	}
}
