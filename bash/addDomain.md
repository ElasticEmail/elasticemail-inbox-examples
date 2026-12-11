# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Bash 4.3 or later, cURL and [jq](https://jqlang.org). From this folder: download the client, and the webhook helper that `verifyWebhook.sh` uses:

```bash
curl -fsSLO https://github.com/ElasticEmail/elasticemail-inbox-bash/releases/latest/download/ElasticEmailInbox
chmod u+x ElasticEmailInbox
curl -fsSLO https://raw.githubusercontent.com/ElasticEmail/elasticemail-inbox-bash/master/webhooks.sh
```

`verifyWebhook.sh` also needs socat and OpenSSL.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```bash
#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
: "${DOMAIN:?Set DOMAIN, e.g. support.example.com.}"
host=https://api.inbox.elasticemail.com

# Calls the client with the key. Prints the JSON body, or prints the problem and stops when the call failed.
inbox() {
    local body
    body=$(./ElasticEmailInbox -sS --host "$host" "$@" "Authorization:Bearer $INBOX_API_KEY") || exit 1
    if ! jq -e 'has("data")' <<<"$body" >/dev/null 2>&1; then
        jq -r '"\(.status) \(.code): \(.detail)"' <<<"$body" >&2 2>/dev/null || printf '%s\n' "$body" >&2
        exit 1
    fi
    printf '%s\n' "$body"
}

domain=$(jq -n --arg name "$DOMAIN" '{name: $name}' | inbox createDomain -)

jq -r '.data | "Create these DNS records for \(.name):", (.dns_records[] | "  \(.type)\t\(.name)  \(.value)")' <<<"$domain"

# The check takes no options, so the body is an empty JSON object.
echo '{}' | inbox verifyDomain domain="$(jq -r .data.id <<<"$domain")" - |
    jq -r '.data | "Status: \(.status)", (.dns_records[] | "  \(if .verified then "ok     " else "missing" end) \(.purpose)")'
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
bash addDomain.sh
```
