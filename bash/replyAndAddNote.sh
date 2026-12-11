#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
: "${MESSAGE_ID:?Set MESSAGE_ID.}"
: "${CONVERSATION_ID:?Set CONVERSATION_ID.}"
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

jq -n '{text: "Thanks, we'"'"'ve refunded the order. It shows on your statement in 3 to 5 days."}' |
    inbox replyToMessage message_id="$MESSAGE_ID" - |
    jq -r '"Replied: \(.data.id)"'

jq -n '{text: "Refund issued in Stripe, ticket can close."}' |
    inbox addNote conversation_id="$CONVERSATION_ID" - |
    jq -r '"Note added: \(.data.id)"'
