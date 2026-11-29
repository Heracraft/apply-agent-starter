#!/usr/bin/env bash
# repose trigger gate for Job Alerts webhooks. Exit 0 admits the event, anything else skips it.
# repose passes the raw body on stdin and the headers as JSON in $REPOSE_PAYLOAD_HEADERS.
# Needs the endpoint's signing secret (whsec_...) stored with: repose secrets set JOBALERTS_SIGNING_SECRET
set -euo pipefail
body=$(mktemp); trap 'rm -f "$body"' EXIT
cat > "$body"                                   # keep the exact bytes; $(cat) would drop a trailing newline

header() { jq -r --arg k "$1" 'to_entries[] | select(.key | ascii_downcase == $k) | .value' "$REPOSE_PAYLOAD_HEADERS" | head -1; }

[ "$(header jobalerts-test)" = "true" ] && { echo "test event received (not starting an agent)"; exit 1; }
[ "$(header jobalerts-event)" = "role.created" ] || { echo "not a role.created event"; exit 1; }

sig=$(header jobalerts-signature)
t=$(printf '%s' "$sig" | tr ',' '\n' | sed -n 's/^ *t=//p')
v1=$(printf '%s' "$sig" | tr ',' '\n' | sed -n 's/^ *v1=//p')
[ -n "$t" ] && [ -n "$v1" ] || { echo "no signature header"; exit 1; }
now=$(date +%s); [ $(( now > t ? now - t : t - now )) -le 300 ] || { echo "signature too old"; exit 1; }

mac=$( { printf '%s.' "$t"; cat "$body"; } | openssl dgst -sha256 -hmac "$JOBALERTS_SIGNING_SECRET" -hex | sed 's/^.* //')
[ "$mac" = "$v1" ] || { echo "bad signature"; exit 1; }
