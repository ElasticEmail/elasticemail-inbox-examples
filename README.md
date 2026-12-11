<div align="center">

<img src=".github/inbox-logo.png" alt="Elastic Email Inbox" width="96" />

# Elastic Email Inbox examples

Runnable examples for the [Elastic Email Inbox](https://elasticemail.com/inbox) API: the same 12 tasks in 12 languages, each one a single file you can run on its own.

[![Languages](https://img.shields.io/badge/languages-12-0A7BBB)](#languages)
[![Examples](https://img.shields.io/badge/examples-12-0A7BBB)](#examples)
[![API](https://img.shields.io/badge/API-v1-0A7BBB)](https://api.inbox.elasticemail.com/v1/openapi.json)
[![MCP](https://img.shields.io/badge/MCP-compatible-5A45FF)](https://github.com/ElasticEmail/elasticemail-inbox-mcp)
[![License: MIT](https://img.shields.io/github/license/ElasticEmail/elasticemail-inbox-examples?color=yellow)](LICENSE)

[![Last commit](https://img.shields.io/github/last-commit/ElasticEmail/elasticemail-inbox-examples?logo=github)](https://github.com/ElasticEmail/elasticemail-inbox-examples/commits/main)
[![Open issues](https://img.shields.io/github/issues/ElasticEmail/elasticemail-inbox-examples?logo=github)](https://github.com/ElasticEmail/elasticemail-inbox-examples/issues)
[![GitHub stars](https://img.shields.io/github/stars/ElasticEmail/elasticemail-inbox-examples?style=flat&logo=github)](https://github.com/ElasticEmail/elasticemail-inbox-examples/stargazers)

[What it does](#what-it-does) •
[Quick start](#quick-start) •
[Examples](#examples) •
[Languages](#languages) •
[AI agents](#use-with-ai-agents) •
[Support](#support)

</div>

---

<p align="center">
  <img src=".github/quickstart.gif" alt="Listing open conversations and sending an email with the Elastic Email Inbox Python examples" width="820" />
</p>

## What it does

Elastic Email Inbox is a shared inbox for teams. Email sent to addresses like support@ or sales@ arrives in one place together with live chat and SMS, and the team assigns each conversation, replies to it and leaves notes for each other.

These examples show your own code doing that work: reading open conversations, replying, sending email, assigning and closing conversations in bulk, receiving webhooks and following the event feed. Every language folder has the same 12 examples, and each example has a walkthrough that explains what it does, the API key scopes it needs and how to run it.

## Quick start

You need an Inbox API key. An Inbox admin creates one in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys); give it only the scopes the examples you run need.

```bash
git clone https://github.com/ElasticEmail/elasticemail-inbox-examples.git
cd elasticemail-inbox-examples/python
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt

export INBOX_API_KEY=cdk_live_...
python3 listInboxes.py
```

`listInboxes` prints the id of every inbox the key can see. Most other examples read one of those ids from `INBOX_ID`. Another language? Open its folder below: its README has the install step and the run command.

## Examples

| Example | What it does | Scopes |
| --- | --- | --- |
| [List inboxes](python/listInboxes.md) | Prints every inbox the key can see, with its id and address. The other examples need one of these ids. | `inboxes:read` |
| [Page through open conversations](python/listOpenConversations.md) | Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false. | `conversations:read` |
| [Read a conversation and download an attachment](python/readConversation.md) | Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes. | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](python/sendEmail.md) | Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice. | `messages:send` |
| [Reply to a message and add an internal note](python/replyAndAddNote.md) | Replies to a message in its thread, then adds a note that only your team sees. | `messages:write` |
| [Assign and close conversations in bulk](python/bulkUpdateConversations.md) | Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest. | `conversations:write` |
| [Search messages](python/searchMessages.md) | Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids. | `messages:read` |
| [Create a webhook endpoint](python/createWebhook.md) | Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away. | `webhooks:write` |
| [Receive webhooks and verify the signature](python/verifyWebhook.md) | A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204. | none |
| [Follow the event feed](python/followEvents.md) | Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL. | `events:subscribe` |
| [Add and verify a custom domain](python/addDomain.md) | Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while. | `domains:write` |
| [Handle errors and rate limits](python/handleErrors.md) | Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more. | `inboxes:read` |

## Languages

| Language | Folder | SDK | Package |
| --- | --- | --- | --- |
| **Bash** | [`bash/`](bash) | [elasticemail-inbox-bash](https://github.com/ElasticEmail/elasticemail-inbox-bash) | [![Release](https://img.shields.io/github/v/release/ElasticEmail/elasticemail-inbox-bash?logo=github&label=)](https://github.com/ElasticEmail/elasticemail-inbox-bash/releases) |
| **C# / .NET** | [`csharp/`](csharp) | [elasticemail-inbox-csharp](https://github.com/ElasticEmail/elasticemail-inbox-csharp) | [![NuGet](https://img.shields.io/nuget/v/ElasticEmail.Inbox?logo=nuget&label=&color=004880)](https://www.nuget.org/packages/ElasticEmail.Inbox) |
| **Go** | [`go/`](go) | [elasticemail-inbox-go](https://github.com/ElasticEmail/elasticemail-inbox-go) | [![Release](https://img.shields.io/github/v/release/ElasticEmail/elasticemail-inbox-go?logo=github&label=)](https://github.com/ElasticEmail/elasticemail-inbox-go/releases) |
| **Java** | [`java/`](java) | [elasticemail-inbox-java](https://github.com/ElasticEmail/elasticemail-inbox-java) | [![Release](https://img.shields.io/github/v/release/ElasticEmail/elasticemail-inbox-java?logo=github&label=)](https://github.com/ElasticEmail/elasticemail-inbox-java/releases) |
| **JavaScript / Node.js** | [`js/`](js) | [elasticemail-inbox-js](https://github.com/ElasticEmail/elasticemail-inbox-js) | [![npm](https://img.shields.io/npm/v/@elasticemail/elasticemail-inbox-client?logo=npm&label=&color=CB3837)](https://www.npmjs.com/package/@elasticemail/elasticemail-inbox-client) |
| **Perl** | [`perl/`](perl) | [elasticemail-inbox-perl](https://github.com/ElasticEmail/elasticemail-inbox-perl) | [![Release](https://img.shields.io/github/v/release/ElasticEmail/elasticemail-inbox-perl?logo=github&label=)](https://github.com/ElasticEmail/elasticemail-inbox-perl/releases) |
| **PHP** | [`php/`](php) | [elasticemail-inbox-php](https://github.com/ElasticEmail/elasticemail-inbox-php) | [![Packagist](https://img.shields.io/packagist/v/elasticemail/elasticemail-inbox-php?logo=packagist&logoColor=white&label=&color=F28D1A)](https://packagist.org/packages/elasticemail/elasticemail-inbox-php) |
| **Python** | [`python/`](python) | [elasticemail-inbox-python](https://github.com/ElasticEmail/elasticemail-inbox-python) | [![PyPI](https://img.shields.io/pypi/v/ElasticEmailInbox?logo=pypi&logoColor=white&label=&color=3775A9)](https://pypi.org/project/ElasticEmailInbox/) |
| **Ruby** | [`ruby/`](ruby) | [elasticemail-inbox-ruby](https://github.com/ElasticEmail/elasticemail-inbox-ruby) | [![RubyGems](https://img.shields.io/gem/v/ElasticEmailInbox?logo=rubygems&logoColor=white&label=&color=E9573F)](https://rubygems.org/gems/ElasticEmailInbox) |
| **Rust** | [`rust/`](rust) | [elasticemail-inbox-rust](https://github.com/ElasticEmail/elasticemail-inbox-rust) | [![crates.io](https://img.shields.io/crates/v/ElasticEmailInbox?logo=rust&label=&color=DEA584)](https://crates.io/crates/ElasticEmailInbox) |
| **Angular** | [`ts-angular/`](ts-angular) | [elasticemail-inbox-ts-angular](https://github.com/ElasticEmail/elasticemail-inbox-ts-angular) | [![npm](https://img.shields.io/npm/v/@elasticemail/elasticemail-inbox-client-ts-angular?logo=npm&label=&color=CB3837)](https://www.npmjs.com/package/@elasticemail/elasticemail-inbox-client-ts-angular) |
| **TypeScript (axios)** | [`ts-axios/`](ts-axios) | [elasticemail-inbox-ts-axios](https://github.com/ElasticEmail/elasticemail-inbox-ts-axios) | [![npm](https://img.shields.io/npm/v/@elasticemail/elasticemail-inbox-client-ts-axios?logo=npm&label=&color=CB3837)](https://www.npmjs.com/package/@elasticemail/elasticemail-inbox-client-ts-axios) |

## How it works

<p align="center">
  <img src=".github/how-it-works.svg" alt="Your app calls the REST API through an SDK, AI agents call the same operations over MCP, and Inbox sends signed events to your webhook endpoint" width="900" />
</p>

Your code calls the Inbox REST API through one of the SDKs. AI agents reach the same operations through the Inbox MCP server. When something happens, such as a new message or an assignment, Inbox posts a signed event to your webhook endpoint, or your code reads it from the event feed.

## Use with AI agents

The [Inbox MCP server](https://github.com/ElasticEmail/elasticemail-inbox-mcp) gives Claude, Cursor, VS Code and other MCP clients the same operations, with the same API key and scopes. No code needed: ask the assistant to list open conversations, draft a reply or close everything that has been quiet for a month.

## More from Elastic Email

- [elasticemail-examples](https://github.com/ElasticEmail/elasticemail-examples): sending email with the Elastic Email API and SMTP in 24 stacks
- [Elastic Email on GitHub](https://github.com/ElasticEmail): every SDK, tool and MCP server

## Support

> [!IMPORTANT]
> The fastest way to get help is the **chat widget in [Elastic Email Inbox](https://inbox.elasticemail.com)**. Support can help with your account, inboxes, domains and API questions.

- 💬 [Chat with support in Inbox](https://inbox.elasticemail.com) (preferred)
- 📄 [OpenAPI document](https://api.inbox.elasticemail.com/v1/openapi.json)
- 🐛 [GitHub issues](https://github.com/ElasticEmail/elasticemail-inbox-examples/issues), for problems with these examples

## Contributing

Fixes and new examples are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md). To report a security issue, follow [SECURITY.md](SECURITY.md).

## License

Released under the [MIT License](LICENSE). Copyright © 2026 Elastic Email.
