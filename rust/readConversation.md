# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```rust
use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, messages_api};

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

    let conversation_id = env::var("CONVERSATION_ID")
        .map_err(|_| "Set CONVERSATION_ID to the conversation to read.")?;

    let page =
        messages_api::list_conversation_messages(&config, &conversation_id, None, Some(100), None)
            .await?;

    let mut first_attachment = None;
    for message in &page.data {
        let direction = serde_json::to_value(message.direction)?; // "inbound", "outbound" or "internal"
        println!(
            "[{}] {} from {}: {}",
            message.created_at,
            direction.as_str().unwrap_or_default(),
            message.from.as_deref().unwrap_or(""),
            message.subject.as_deref().unwrap_or("")
        );
        let text: String = message
            .text
            .as_deref()
            .unwrap_or("")
            .trim()
            .chars()
            .take(200)
            .collect();
        println!("{text}");
        if first_attachment.is_none() {
            if let Some(attachment) = message.attachments.first() {
                first_attachment = Some((message.id.clone(), attachment.id.clone()));
            }
        }
    }

    if let Some((message_id, attachment_id)) = first_attachment {
        let download =
            messages_api::get_message_attachment(&config, &message_id, &attachment_id, None)
                .await?;
        println!(
            "Download {} before {}: {}",
            download.data.filename.as_deref().unwrap_or("attachment"),
            download.data.expires_at,
            download.data.download_url
        );
    }
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
cargo run --bin readConversation
```
