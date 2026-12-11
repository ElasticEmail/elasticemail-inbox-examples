#!/usr/bin/env bash
# Run it in the directory that holds the ElasticEmailInbox client. Needs jq to read the JSON responses.
set -euo pipefail

: "${INBOX_API_KEY:?Set INBOX_API_KEY to an Elastic Email Inbox API key.}"
host=https://api.inbox.elasticemail.com

# curl -D writes the status line and response headers here; the client prints only the body.
headers=$(mktemp)
trap 'rm -f "$headers"' EXIT

list_inboxes() {
    ./ElasticEmailInbox -sS -D "$headers" --host "$host" listInboxes limit=10 "Authorization:Bearer $INBOX_API_KEY"
}
status() { awk 'NR == 1 { print $2 }' "$headers"; }
header() { tr -d '\r' <"$headers" | awk -F': *' -v name="$1" 'tolower($1) == name { print $2 }'; }

body=$(list_inboxes)
if [[ $(status) == 429 ]]; then
    retry_after=$(header retry-after)
    sleep "${retry_after:-1}"
    body=$(list_inboxes)
fi

if [[ $(status) == 2* ]]; then
    echo "$(jq '.data | length' <<<"$body") inboxes"
else
    jq -r --arg status "$(status)" '
        "\($status) \(.code // ""): \(.detail // "")",
        (.remedies // [] | .[] | "  - \(.summary)"),
        "request_id: \(.request_id // "") (quote it to support)"' <<<"$body"
fi
