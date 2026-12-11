# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```bash
#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
: "${INBOX_ID:?Set INBOX_ID.}"
: "${TO_ADDRESS:?Set TO_ADDRESS.}"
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

# One key per email. Reuse it only to retry this same send.
idempotency_key=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')

jq -n --arg to "$TO_ADDRESS" '{
    to: [$to],
    subject: "Your order has shipped",
    text: "Hi, your order A-1042 is on its way."
}' | inbox sendEmail inbox_id="$INBOX_ID" "Idempotency-Key:$idempotency_key" - |
    jq -r '.data | "Sent message \(.id) in conversation \(.conversation_id) (\(.status))"'
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
bash sendEmail.sh
```
