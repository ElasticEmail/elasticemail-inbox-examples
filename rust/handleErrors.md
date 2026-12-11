# Handle errors and rate limits

Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

## Code

```rust
use std::env;
use std::time::Duration;

use ElasticEmailInbox::apis::configuration::Configuration;
use ElasticEmailInbox::apis::inboxes_api::{self, ListInboxesError};
use ElasticEmailInbox::apis::Error;
use ElasticEmailInbox::models::ListInboxesResponse;

async fn list_inboxes(
    config: &Configuration,
) -> Result<ListInboxesResponse, Error<ListInboxesError>> {
    inboxes_api::list_inboxes(config, None, Some(10), None).await
}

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

    let mut result = list_inboxes(&config).await;
    if matches!(&result, Err(Error::ResponseError(e)) if e.status == 429) {
        // The generated client returns an error's status and body but not its headers, so Retry-After
        // isn't available here. 60 seconds is the length of the per-key and per-organization windows.
        tokio::time::sleep(Duration::from_secs(60)).await;
        result = list_inboxes(&config).await;
    }

    match result {
        Ok(inboxes) => println!("{} inboxes", inboxes.data.len()),
        Err(Error::ResponseError(e)) => {
            // Read the problem as JSON: models::Problem has a closed enum for `code` and would
            // fail on a code added after this SDK was generated.
            let problem: serde_json::Value = serde_json::from_str(&e.content).unwrap_or_default();
            let field = |name: &str| problem[name].as_str().unwrap_or("").to_string();
            println!(
                "{} {}: {}",
                e.status.as_u16(),
                field("code"),
                field("detail")
            );
            for remedy in problem["remedies"].as_array().into_iter().flatten() {
                println!("  - {}", remedy["summary"].as_str().unwrap_or(""));
            }
            println!("request_id: {} (quote it to support)", field("request_id"));
        }
        Err(e) => return Err(e.into()),
    }
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
cargo run --bin handleErrors
```
