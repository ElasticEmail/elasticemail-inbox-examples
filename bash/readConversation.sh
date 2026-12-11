#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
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

page=$(inbox listConversationMessages conversation_id="$CONVERSATION_ID" limit=100)
jq -r '.data[] | "[\(.created_at)] \(.direction) from \(.from // ""): \(.subject // "")",
    ((.text // "") | gsub("^\\s+|\\s+$"; "") | .[0:200])' <<<"$page"

first=$(jq -r 'first(.data[] | select((.attachments // []) | length > 0) | "\(.id) \(.attachments[0].id)") // empty' <<<"$page")
if [[ -n $first ]]; then
    read -r message_id attachment_id <<<"$first"
    inbox getMessageAttachment message_id="$message_id" attachment_id="$attachment_id" |
        jq -r '.data | "Download \(.filename) before \(.expires_at): \(.download_url)"'
fi
