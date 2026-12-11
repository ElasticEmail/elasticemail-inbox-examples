# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```rust
use std::collections::HashSet;
use std::env;
use std::io::{self, BufRead, BufReader, Read, Write};
use std::net::{TcpListener, TcpStream};

use ElasticEmailInbox::webhooks;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let secret = env::var("INBOX_WEBHOOK_SECRET").map_err(|_| {
        "Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint."
    })?;
    let mut seen_ids = HashSet::new(); // use a database in production: deliveries can repeat

    // A minimal HTTP/1.1 server from the standard library. In production, use your web framework.
    let listener = TcpListener::bind("0.0.0.0:8080")?;
    for stream in listener.incoming() {
        if let Err(e) = handle(stream?, &secret, &mut seen_ids) {
            eprintln!("request failed: {e}");
        }
    }
    Ok(())
}

fn handle(mut stream: TcpStream, secret: &str, seen_ids: &mut HashSet<String>) -> io::Result<()> {
    let mut reader = BufReader::new(&stream);
    let mut line = String::new();
    reader.read_line(&mut line)?; // request line, e.g. "POST /hooks/inbox HTTP/1.1"
    let mut headers = Vec::new();
    loop {
        line.clear();
        reader.read_line(&mut line)?;
        let header = line.trim_end();
        if header.is_empty() {
            break;
        }
        if let Some((name, value)) = header.split_once(':') {
            headers.push((name.trim().to_string(), value.trim().to_string()));
        }
    }
    let length = headers
        .iter()
        .find(|(name, _)| name.eq_ignore_ascii_case("content-length"))
        .and_then(|(_, value)| value.parse().ok())
        .unwrap_or(0);
    let mut raw_body = vec![0; length];
    reader.read_exact(&mut raw_body)?;

    let status =
        if !webhooks::verify_webhook(secret, headers.iter().map(|(n, v)| (n, v)), &raw_body) {
            "401 Unauthorized"
        } else if let Ok(event) = serde_json::from_slice::<serde_json::Value>(&raw_body) {
            let id = event["id"].as_str().unwrap_or_default().to_string();
            if seen_ids.insert(id) {
                let inbox_id = event["inbox_id"].as_str().unwrap_or("none");
                println!(
                    "{} for inbox {}",
                    event["type"].as_str().unwrap_or(""),
                    inbox_id
                );
            }
            "204 No Content"
        } else {
            "400 Bad Request"
        };
    write!(
        stream,
        "HTTP/1.1 {status}\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
    )
}
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
cargo run --bin verifyWebhook
```
