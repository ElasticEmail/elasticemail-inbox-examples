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
