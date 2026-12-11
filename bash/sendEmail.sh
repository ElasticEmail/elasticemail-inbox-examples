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
