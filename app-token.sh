#!/bin/bash
# Prints an installation token of the App for this repository, or with
# --about, what the App is and where it is installed. Needs CLIENT_ID and KEY.
set -euo pipefail
b64() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }
now=$(date +%s)
head=$(printf '{"alg":"RS256","typ":"JWT"}' | b64)
body=$(printf '{"iat":%d,"exp":%d,"iss":"%s"}' $((now - 60)) $((now + 300)) "$CLIENT_ID" | b64)
sig=$(printf '%s.%s' "$head" "$body" | openssl dgst -sha256 -sign <(printf '%s\n' "$KEY") -binary | b64)
jwt="$head.$body.$sig"
api() { curl -sS --fail-with-body -H "Authorization: Bearer $jwt" -H "Accept: application/vnd.github+json" "$@"; }
if [ "${1:-}" = --about ]; then
    api https://api.github.com/app | jq '{id, slug, permissions}'
    api https://api.github.com/app/installations | jq '.[] | {account: .account.login, repository_selection, permissions}'
    api "https://api.github.com/repos/$GITHUB_REPOSITORY/installation" | jq '{installed_here: .id}'
    exit
fi
id=$(api "https://api.github.com/repos/$GITHUB_REPOSITORY/installation" | jq -r .id)
api -X POST "https://api.github.com/app/installations/$id/access_tokens" | jq -r .token
