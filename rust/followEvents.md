# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `events:subscribe` scope |
| `CONSUMER` | a name for this reader's checkpoint |

## Code

```rust
use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, events_api, Error};
use ElasticEmailInbox::models::{Event, PutEventCheckpointRequest};

/// created_at, type and id: the fields every event has.
fn describe(event: &Event) -> (&str, &str, &str) {
    match event {
        Event::MessageReceived(e) => (e.created_at.as_str(), "message.received", e.id.as_str()),
        Event::MessageSpam(e) => (e.created_at.as_str(), "message.spam", e.id.as_str()),
        Event::MessageSent(e) => (e.created_at.as_str(), "message.sent", e.id.as_str()),
        Event::MessageFailed(e) => (e.created_at.as_str(), "message.failed", e.id.as_str()),
        Event::MessageOpened(e) => (e.created_at.as_str(), "message.opened", e.id.as_str()),
        Event::ConversationStatusChanged(e) => (
            e.created_at.as_str(),
            "conversation.status_changed",
            e.id.as_str(),
        ),
        Event::ConversationAssigned(e) => (
            e.created_at.as_str(),
            "conversation.assigned",
            e.id.as_str(),
        ),
        Event::DomainVerified(e) => (e.created_at.as_str(), "domain.verified", e.id.as_str()),
        Event::Ping(e) => (e.created_at.as_str(), "ping", e.id.as_str()),
    }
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

    let consumer = env::var("CONSUMER").unwrap_or_else(|_| "example-reader".to_string());

    let mut after = match events_api::get_event_checkpoint(&config, &consumer).await {
        Ok(checkpoint) => Some(checkpoint.data.cursor),
        // first run: start at the oldest event still kept (30 days)
        Err(Error::ResponseError(e)) if e.status == 404 => None,
        Err(e) => return Err(e.into()),
    };

    loop {
        // Holds up to 30 seconds when there is nothing new.
        let page = events_api::list_events(
            &config,
            after.as_deref(),
            None,
            None,
            None,
            Some(100),
            Some(30),
        )
        .await?;
        for event in &page.data {
            let (created_at, kind, id) = describe(event);
            println!("{created_at}  {kind}  {id}");
        }
        if let Some(next) = page.next_cursor {
            events_api::put_event_checkpoint(
                &config,
                &consumer,
                PutEventCheckpointRequest::new(next.clone()),
            )
            .await?;
            after = Some(next);
        }
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONSUMER=...
cargo run --bin followEvents
```
