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
