#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
: "${WEBHOOK_URL:?Set WEBHOOK_URL.}"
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

created=$(jq -n --arg url "$WEBHOOK_URL" '{
    url: $url,
    event_types: ["message.received", "message.failed"],
    description: "Order desk"
}' | inbox createWebhook -)

echo "Webhook $(jq -r .data.id <<<"$created") created."
# Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.sh.
echo "Signing secret: $(jq -r .data.secret <<<"$created")"
