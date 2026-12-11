#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
: "${INBOX_ID:?Set INBOX_ID.}"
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

cursor=
while :; do
    page=$(inbox listConversations inbox_id="$INBOX_ID" status=open limit=50 cursor="$cursor")
    jq -r '.data[] | "\(.id)  \(.subject // "(no subject)")  \(.message_count) message\(if .message_count == 1 then "" else "s" end)"' <<<"$page"
    [[ $(jq -r .has_more <<<"$page") == true ]] || break
    cursor=$(jq -r .next_cursor <<<"$page")
done
