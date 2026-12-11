# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```bash
#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
: "${CONVERSATION_IDS:?Set CONVERSATION_IDS to comma-separated conversation ids.}"
: "${ASSIGNEE_ID:?Set ASSIGNEE_ID.}"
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

request=$(jq -n --arg ids "$CONVERSATION_IDS" --arg assignee "$ASSIGNEE_ID" '{
    conversation_ids: ($ids | split(",") | map(gsub("^\\s+|\\s+$"; "")) | map(select(length > 0))),
    assignee_id: $assignee,
    status: "closed"
}')

result=$(inbox batchUpdateConversations - <<<"$request")
echo "Updated $(jq .data.succeeded <<<"$result") of $(jq '.conversation_ids | length' <<<"$request")"
jq -r '.data.failed[] | "  \(.conversation_id): \(.code)"' <<<"$result"
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
bash bulkUpdateConversations.sh
```
