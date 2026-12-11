# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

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
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
go run addDomain.go
```
