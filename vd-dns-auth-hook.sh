#!/bin/bash
set -euo pipefail

source "$HOME/.env-valuedomain-key"
DOMAIN="$VALUEDOMAIN_DOMAIN"
API_KEY="$VALUEDOMAIN_API_KEY"
API_BASE="https://api.value-domain.com/v1/domains/${DOMAIN}/dns"

RECORDS=$(curl -s -X GET "$API_BASE" -H "Authorization: Bearer ${API_KEY}" \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['results']['records'])")

SUBDOMAIN="${CERTBOT_DOMAIN%%.$DOMAIN}"
RECORDS=$(echo "$RECORDS" | grep -v "_acme-challenge")
UPDATED=$(printf '%s\ntxt _acme-challenge.%s "%s"\n' "$RECORDS" "$SUBDOMAIN" "$CERTBOT_VALIDATION")

PAYLOAD=$(python3 -c "import json,sys; print(json.dumps({'records': sys.stdin.read()}))" <<< "$UPDATED")

curl -s -X PUT "$API_BASE" \
  -H "Authorization: Bearer ${API_KEY}" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD" > /dev/null

sleep 30
