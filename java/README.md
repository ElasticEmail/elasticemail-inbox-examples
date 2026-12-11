# Elastic Email Inbox Java examples

These use the [Inbox Java SDK](https://github.com/ElasticEmail/elasticemail-inbox-java). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Java 11 or later and Maven. The Inbox Java SDK isn't on Maven Central yet, so build it from its repository and put its classpath in `CLASSPATH`, which `java` reads. From this folder:

```bash
git clone https://github.com/ElasticEmail/elasticemail-inbox-java.git
(cd elasticemail-inbox-java && mvn -q -DskipTests package)
export CLASSPATH="$PWD/elasticemail-inbox-java/target/classes:$PWD/elasticemail-inbox-java/target/lib/*"
```

`mvn package` compiles the SDK and copies its dependencies (OkHttp, Gson) to `target/lib/`. On Windows, separate classpath entries with `;`.

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.java` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.java` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.java` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.java` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.java` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.java` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.java` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.java` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.java` | none |
| [Follow the event feed](followEvents.md) | `followEvents.java` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.java` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.java` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
java listInboxes.java
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.
