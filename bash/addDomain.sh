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
