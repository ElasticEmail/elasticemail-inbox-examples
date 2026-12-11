//go:build ignore

package main

import (
	"context"
	"fmt"
	"log"
	"os"
	"strings"

	inbox "github.com/ElasticEmail/elasticemail-inbox-go"
)

func main() {
	apiKey := os.Getenv("INBOX_API_KEY")
	if apiKey == "" {
		log.Fatal("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
	}
	ctx := context.WithValue(context.Background(), inbox.ContextAccessToken, apiKey)
	client := inbox.NewAPIClient(inbox.NewConfiguration())

	var conversationIDs []string
	for _, id := range strings.Split(os.Getenv("CONVERSATION_IDS"), ",") {
		if id = strings.TrimSpace(id); id != "" {
			conversationIDs = append(conversationIDs, id)
		}
	}
	assigneeID := os.Getenv("ASSIGNEE_ID")
	if len(conversationIDs) == 0 || assigneeID == "" {
		log.Fatal("Set CONVERSATION_IDS to comma-separated conversation ids and ASSIGNEE_ID to the agent to assign.")
	}

	update := inbox.NewBatchUpdateConversationsRequest(conversationIDs)
	update.SetAssigneeId(assigneeID)
	update.SetStatus("closed")

	result, _, err := client.ConversationsAPI.BatchUpdateConversations(ctx).
		BatchUpdateConversationsRequest(*update).
		Execute()
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Updated %d of %d\n", result.Data.Succeeded, len(conversationIDs))
	for _, failure := range result.Data.Failed {
		fmt.Printf("  %s: %s\n", failure.ConversationId, failure.Code)
	}
}
