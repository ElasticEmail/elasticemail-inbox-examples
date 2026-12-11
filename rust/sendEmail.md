# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```rust
use std::env;

use uuid::Uuid;
use ElasticEmailInbox::apis::{configuration::Configuration, messages_api};
use ElasticEmailInbox::models::SendEmailRequest;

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

    let inbox_id = env::var("INBOX_ID").map_err(|_| "Set INBOX_ID to the inbox to send from.")?;
    let to_address =
        env::var("TO_ADDRESS").map_err(|_| "Set TO_ADDRESS to where to send the test email.")?;

    // One key per email. Reuse it only to retry this same send.
    let idempotency_key = Uuid::new_v4().to_string();

    let mut email = SendEmailRequest::new(vec![to_address], "Your order has shipped".to_string());
    email.text = Some("Hi, your order A-1042 is on its way.".to_string());

    let sent = messages_api::send_email(&config, &inbox_id, email, Some(&idempotency_key)).await?;
    let status = serde_json::to_value(sent.data.status)?; // the API's value, e.g. "queued"
    println!(
        "Sent message {} in conversation {} ({})",
        sent.data.id,
        sent.data.conversation_id,
        status.as_str().unwrap_or_default()
    );
    Ok(())
}
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
cargo run --bin sendEmail
```
