# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:write` scope |
| `MESSAGE_ID` | the message to reply to |
| `CONVERSATION_ID` | its conversation, for the note |

## Code

```rust
use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, messages_api};
use ElasticEmailInbox::models::{AddNoteRequest, ReplyToMessageRequest};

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

    let message_id =
        env::var("MESSAGE_ID").map_err(|_| "Set MESSAGE_ID to the message to reply to.")?;
    let conversation_id =
        env::var("CONVERSATION_ID").map_err(|_| "Set CONVERSATION_ID to its conversation.")?;

    let mut reply = ReplyToMessageRequest::new();
    reply.text = Some(
        "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.".to_string(),
    );
    let replied = messages_api::reply_to_message(&config, &message_id, None, Some(reply)).await?;
    println!("Replied: {}", replied.data.id);

    let mut note = AddNoteRequest::new();
    note.text = Some("Refund issued in Stripe, ticket can close.".to_string());
    let added = messages_api::add_note(&config, &conversation_id, None, Some(note)).await?;
    println!("Note added: {}", added.data.id);
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
export MESSAGE_ID=...
export CONVERSATION_ID=...
cargo run --bin replyAndAddNote
```
