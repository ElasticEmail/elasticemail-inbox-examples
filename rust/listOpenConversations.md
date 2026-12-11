# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

## Code

```rust
use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, conversations_api};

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

    let inbox_id = env::var("INBOX_ID").map_err(|_| "Set INBOX_ID to the inbox to read.")?;

    let mut cursor: Option<String> = None;
    loop {
        let page = conversations_api::list_conversations(
            &config,
            Some(&inbox_id), // inbox_id
            Some("open"),    // status
            None,            // channel_type
            None,            // assignee_id
            None,            // team_id
            None,            // tag_id
            None,            // is_spam
            None,            // created_after
            None,            // created_before
            None,            // updated_after
            None,            // updated_before
            None,            // include_total
            Some(50),        // limit
            cursor.as_deref(),
        )
        .await?;
        for conversation in &page.data {
            let subject = conversation.subject.as_deref().unwrap_or("(no subject)");
            let noun = if conversation.message_count == 1 {
                "message"
            } else {
                "messages"
            };
            println!(
                "{}  {}  {} {}",
                conversation.id, subject, conversation.message_count, noun
            );
        }
        if !page.has_more {
            break;
        }
        cursor = page.next_cursor;
    }
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
cargo run --bin listOpenConversations
```
