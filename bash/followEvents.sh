#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
consumer=${CONSUMER:-example-reader}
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

checkpoint=$(./ElasticEmailInbox -sS --host "$host" getEventCheckpoint consumer="$consumer" \
    "Authorization:Bearer $INBOX_API_KEY")
if jq -e 'has("data")' <<<"$checkpoint" >/dev/null; then
    after=$(jq -r .data.cursor <<<"$checkpoint")
elif [[ $(jq -r .code <<<"$checkpoint") == event_checkpoint_not_found ]]; then
    after= # first run: start at the oldest event still kept (30 days)
else
    jq -r '"\(.status) \(.code): \(.detail)"' <<<"$checkpoint" >&2
    exit 1
fi

while :; do
    # Holds up to 30 seconds when there is nothing new.
    page=$(inbox listEvents after="$after" limit=100 wait=30)
    jq -r '.data[] | "\(.created_at)  \(.type)  \(.id)"' <<<"$page"
    next=$(jq -r '.next_cursor // empty' <<<"$page")
    if [[ -n $next ]]; then
        after=$next
        jq -n --arg cursor "$after" '{cursor: $cursor}' | inbox putEventCheckpoint consumer="$consumer" - >/dev/null
    fi
done
