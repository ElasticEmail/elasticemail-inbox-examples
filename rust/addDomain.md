# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```rust
use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, domains_api};
use ElasticEmailInbox::models::CreateDomainRequest;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let api_key = env::var("INBOX_API_KEY")
        .ok()
        .filter(|key| !key.is_empty())
        .ok_or("Set INBOX_API_KEY to an Elastic Email Inbox API key.")?;
    let config = Configuration {
        bearer_access_token: Some(api_key),
        ..Configuration::default()
    };

    let name = env::var("DOMAIN")
        .map_err(|_| "Set DOMAIN to the domain to add, e.g. support.example.com.")?;

    let domain = domains_api::create_domain(&config, CreateDomainRequest::new(name), None)
        .await?
        .data;

    println!("Create these DNS records for {}:", domain.name);
    for record in &domain.dns_records {
        let kind = serde_json::to_value(record.r#type)?; // the API's values: "MX", "TXT", "CNAME" …
        let kind = kind.as_str().unwrap_or_default();
        println!(
            "  {:5} {}  {}",
            kind,
            record.name,
            record.value.as_deref().unwrap_or("")
        );
    }

    let checked = domains_api::verify_domain(&config, &domain.id, None, None)
        .await?
        .data;
    println!(
        "Status: {}",
        serde_json::to_value(checked.status)?
            .as_str()
            .unwrap_or_default()
    );
    for record in &checked.dns_records {
        let state = if record.verified {
            "ok     "
        } else {
            "missing"
        };
        let purpose = serde_json::to_value(record.purpose)?;
        println!("  {} {}", state, purpose.as_str().unwrap_or_default());
    }
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
cargo run --bin addDomain
```
