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

	name := os.Getenv("DOMAIN")
	if name == "" {
		log.Fatal("Set DOMAIN to the domain to add, e.g. support.example.com.")
	}

	created, _, err := client.DomainsAPI.CreateDomain(ctx).
		CreateDomainRequest(*inbox.NewCreateDomainRequest(name)).
		Execute()
	if err != nil {
		log.Fatal(err)
	}
	domain := created.Data

	fmt.Printf("Create these DNS records for %s:\n", domain.Name)
	for _, record := range domain.DnsRecords {
		fmt.Printf("  %-5s %s  %s\n", record.Type, record.Name, record.GetValue())
	}

	checked, _, err := client.DomainsAPI.VerifyDomain(ctx, domain.Id).Execute()
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Status: %s\n", checked.Data.Status)
	for _, record := range checked.Data.DnsRecords {
		state := "missing"
		if record.Verified {
			state = "ok     "
		}
		fmt.Printf("  %s %s\n", state, record.Purpose)
	}
}
