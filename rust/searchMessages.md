# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

## Code

```rust
use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, search_api};
use ElasticEmailInbox::models::SearchMessagesRequest;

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

    let query = env::var("QUERY").map_err(|_| "Set QUERY to what to search for.")?;

    let mut search = SearchMessagesRequest::new(query);
    search.limit = Some(20);
    let results = search_api::search_messages(&config, search).await?;
    for hit in &results.data {
        let subject = hit.subject.as_deref().unwrap_or("(no subject)");
        println!(
            "{}  {}  conversation {}",
            hit.created_at, subject, hit.conversation_id
        );
    }
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
cargo run --bin searchMessages
```
