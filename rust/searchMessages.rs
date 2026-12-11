use std::env;

use ElasticEmailInbox::apis::{configuration::Configuration, search_api};
use ElasticEmailInbox::models::SearchMessagesRequest;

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

    let query = env::var("QUERY").map_err(|_| "Set QUERY to what to search for.")?;

    let mut search = SearchMessagesRequest::new(query);
    search.limit = Some(20);
    let results = search_api::search_messages(&config, search).await?;
    for hit in &results.data {
        let subject = hit.subject.as_deref().unwrap_or("(no subject)");
        println!(
            "{}  {}  conversation {}",
            hit.created_at, subject, hit.conversation_id
        );
    }
    Ok(())
}
