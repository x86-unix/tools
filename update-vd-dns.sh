#!/bin/bash
set -euo pipefail

DOMAIN="x86-unix.com"
HOSTNAME="home"
API_KEY_FILE="$HOME/.env-valuedomain-key"
API_BASE="https://api.value-domain.com/v1/domains/${DOMAIN}/dns"

# Load API key
if [[ ! -f "$API_KEY_FILE" ]]; then
  echo "ERROR: API key file not found: $API_KEY_FILE" >&2
  exit 1
fi
API_KEY=$(cat "$API_KEY_FILE" | tr -d '[:space:]')

# Get current global IP
MY_IP=$(curl -s ifconfig.io | tr -d '[:space:]')
if [[ -z "$MY_IP" ]]; then
  echo "ERROR: Failed to get global IP" >&2
  exit 1
fi
echo "Current IP: $MY_IP"

# Get current DNS records
RESPONSE=$(curl -s -X GET "$API_BASE" -H "Authorization: Bearer ${API_KEY}")

# Check for errors
if echo "$RESPONSE" | python3 -c "import sys,json; d=json.load(sys.stdin); sys.exit(0 if 'results' in d else 1)" 2>/dev/null; then
  RECORDS=$(echo "$RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin)['results']['records'])")
else
  echo "ERROR: Failed to get DNS records" >&2
  echo "$RESPONSE" >&2
  exit 1
fi

echo "--- Current records ---"
echo "$RECORDS"
echo "----------------------"

# Skip if IP is already set
CURRENT_IP=$(echo "$RECORDS" | grep -iE "^a\s+${HOSTNAME}\s+" | awk '{print $3}')
if [[ "$CURRENT_IP" == "$MY_IP" ]]; then
  echo "IP unchanged ($MY_IP). Skipping update."
  exit 0
fi

# Update or add the home A record
if [[ -n "$CURRENT_IP" ]]; then
  UPDATED=$(echo "$RECORDS" | sed -E "s/^(a\s+${HOSTNAME}\s+).*/a ${HOSTNAME} ${MY_IP}/i")
  echo "Updating existing A record for ${HOSTNAME} (${CURRENT_IP} -> ${MY_IP})"
else
  UPDATED=$(printf '%s\na %s %s\n' "$RECORDS" "$HOSTNAME" "$MY_IP")
  echo "Adding new A record for ${HOSTNAME}"
fi

echo "--- New records ---"
echo "$UPDATED"
echo "-------------------"

PAYLOAD=$(python3 -c "
import json,sys
records = sys.stdin.read()
print(json.dumps({'records': records}))
" <<< "$UPDATED")

RESULT=$(curl -s -X PUT "$API_BASE" \
  -H "Authorization: Bearer ${API_KEY}" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD")

echo "API Response: $RESULT"
