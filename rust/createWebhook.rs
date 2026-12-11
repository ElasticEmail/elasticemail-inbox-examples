use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, webhooks_api};
use ElasticEmailInbox::models::{create_webhook_request::EventTypes, CreateWebhookRequest};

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

    let url =
        env::var("WEBHOOK_URL").map_err(|_| "Set WEBHOOK_URL to your public https endpoint.")?;

    let mut webhook = CreateWebhookRequest::new(
        url,
        vec![EventTypes::MessageReceived, EventTypes::MessageFailed],
    );
    webhook.description = Some("Order desk".to_string());

    let created = webhooks_api::create_webhook(&config, webhook, None).await?;
    println!("Webhook {} created.", created.data.id);
    // Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.rs.
    println!(
        "Signing secret: {}",
        created.data.secret.as_deref().unwrap_or("")
    );
    Ok(())
}
