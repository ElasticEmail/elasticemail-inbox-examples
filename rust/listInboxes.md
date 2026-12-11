# List inboxes

Prints every inbox the key can see, with its id and address. The other examples need one of these ids.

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

use ElasticEmailInbox::apis::{configuration::Configuration, inboxes_api};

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

    let inboxes = inboxes_api::list_inboxes(&config, None, Some(100), None).await?;
    for inbox in inboxes.data {
        let name = inbox.display_name.as_deref().unwrap_or("no name");
        println!("{}  {}  ({})", inbox.id, inbox.email_address, name);
    }
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
cargo run --bin listInboxes
```
