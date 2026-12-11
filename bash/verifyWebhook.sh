#!/usr/bin/env bash
# `bash verifyWebhook.sh` listens on port 8080 with socat, which runs this script again for each request:
# the request arrives on stdin and whatever the script prints is the response. Run it in a directory that
# holds webhooks.sh from the elasticemail-inbox-bash repository. Needs socat, jq, OpenSSL and base64.
set -euo pipefail

: "${INBOX_WEBHOOK_SECRET:?Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.}"

if [[ ${1:-} != --handle ]]; then
    exec socat TCP-LISTEN:8080,reuseaddr,fork EXEC:"bash $0 --handle"
fi

. ./webhooks.sh

seen_ids=${TMPDIR:-/tmp}/inbox-webhook-seen-ids # use a database in production: deliveries can repeat
headers=$(mktemp)
body=$(mktemp)
trap 'rm -f "$headers" "$body"' EXIT

respond() { printf 'HTTP/1.1 %s\r\nContent-Length: 0\r\nConnection: close\r\n\r\n' "$1"; }

# Request line, then headers up to the empty line, then Content-Length bytes of body.
read -r method _ || exit 0
length=0
while IFS= read -r line; do
    line=${line%$'\r'}
    [[ -n $line ]] || break
    printf '%s\n' "$line" >>"$headers"
    if [[ ${line,,} == content-length:* ]]; then
        length=${line#*:}
        length=${length//[!0-9]/}
    fi
done
head -c "${length:-0}" >"$body"

if [[ $method != POST ]]; then
    respond '405 Method Not Allowed'
    exit 0
fi
if ! inbox_verify_webhook "$INBOX_WEBHOOK_SECRET" "$headers" "$body"; then
    respond '401 Unauthorized'
    exit 0
fi

# stdout goes back to the sender, so log to stderr.
id=$(jq -r .id "$body")
if ! grep -qxF "$id" "$seen_ids" 2>/dev/null; then
    echo "$id" >>"$seen_ids"
    jq -r '"\(.type) for inbox \(.inbox_id // "-")"' "$body" >&2
fi
respond '204 No Content'
