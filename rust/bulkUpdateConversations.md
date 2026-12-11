# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```rust
use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, conversations_api};
use ElasticEmailInbox::models::{
    batch_update_conversations_request::Status, BatchUpdateConversationsRequest,
};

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

    let conversation_ids: Vec<String> = env::var("CONVERSATION_IDS")
        .map_err(|_| "Set CONVERSATION_IDS to comma-separated conversation ids.")?
        .split(',')
        .map(str::trim)
        .filter(|id| !id.is_empty())
        .map(String::from)
        .collect();
    let assignee_id =
        env::var("ASSIGNEE_ID").map_err(|_| "Set ASSIGNEE_ID to the agent to assign.")?;

    let mut update = BatchUpdateConversationsRequest::new(conversation_ids.clone());
    update.assignee_id = Some(Some(assignee_id));
    update.status = Some(Status::Closed);

    let result = conversations_api::batch_update_conversations(&config, update, None).await?;
    println!(
        "Updated {} of {}",
        result.data.succeeded,
        conversation_ids.len()
    );
    for failure in &result.data.failed {
        let code = serde_json::to_value(failure.code)?; // the API's value, e.g. "conversation_not_found"
        println!(
            "  {}: {}",
            failure.conversation_id,
            code.as_str().unwrap_or_default()
        );
    }
    Ok(())
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
cargo run --bin bulkUpdateConversations
```
