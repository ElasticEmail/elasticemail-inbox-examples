//go:build ignore

package main

import (
	"context"
	"crypto/rand"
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
	toAddress := os.Getenv("TO_ADDRESS")
	if inboxID == "" || toAddress == "" {
		log.Fatal("Set INBOX_ID to the inbox to send from and TO_ADDRESS to the recipient.")
	}

	// One key per email. Reuse it only to retry this same send.
	idempotencyKey := newIdempotencyKey()

	email := inbox.NewSendEmailRequest([]string{toAddress}, "Your order has shipped")
	email.SetText("Hi, your order A-1042 is on its way.")

	sent, _, err := client.MessagesAPI.SendEmail(ctx, inboxID).
		SendEmailRequest(*email).
		IdempotencyKey(idempotencyKey).
		Execute()
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Sent message %s in conversation %s (%s)\n", sent.Data.Id, sent.Data.ConversationId, sent.Data.Status)
}

// newIdempotencyKey returns a random UUID v4, built with crypto/rand so the example needs no extra module.
func newIdempotencyKey() string {
	b := make([]byte, 16)
	if _, err := rand.Read(b); err != nil {
		log.Fatal(err)
	}
	b[6] = b[6]&0x0f | 0x40
	b[8] = b[8]&0x3f | 0x80
	return fmt.Sprintf("%x-%x-%x-%x-%x", b[0:4], b[4:6], b[6:8], b[8:10], b[10:])
}
