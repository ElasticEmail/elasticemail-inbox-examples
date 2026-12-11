//go:build ignore

package main

import (
	"context"
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"strconv"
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

	listInboxes := func() (*inbox.ListInboxesResponse, *http.Response, error) {
		return client.InboxesAPI.ListInboxes(ctx).Limit(10).Execute()
	}

	inboxes, httpRes, err := listInboxes()
	if err != nil && httpRes != nil && httpRes.StatusCode == http.StatusTooManyRequests {
		seconds, convErr := strconv.Atoi(httpRes.Header.Get("Retry-After"))
		if convErr != nil {
			seconds = 1
		}
		time.Sleep(time.Duration(seconds) * time.Second)
		inboxes, httpRes, err = listInboxes()
	}
	if err == nil {
		fmt.Printf("%d inboxes\n", len(inboxes.Data))
		return
	}

	var apiErr *inbox.GenericOpenAPIError
	if !errors.As(err, &apiErr) || httpRes == nil {
		log.Fatal(err) // no response: DNS, TLS, timeout
	}
	problem, ok := apiErr.Model().(inbox.Problem)
	if !ok {
		log.Fatalf("%d: %s", httpRes.StatusCode, apiErr.Body())
	}
	fmt.Printf("%d %s: %s\n", httpRes.StatusCode, problem.Code, problem.Detail)
	for _, remedy := range problem.Remedies {
		fmt.Printf("  - %s\n", remedy.Summary)
	}
	fmt.Printf("request_id: %s (quote it to support)\n", problem.RequestId)
}
