#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$BASE_DIR"

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <username> <new-password>"
  exit 1
fi

USERNAME="$1"
NEW_PASSWORD="$2"
API_BASE="http://127.0.0.1:8080/api/principal"
ADMIN_USER="${STALWART_ADMIN_USER:-admin}"
ADMIN_PASSWORD="${STALWART_ADMIN_PASSWORD:-}"

if [[ -f .env ]]; then
  ADMIN_USER="$(grep -E '^STALWART_ADMIN_USER=' .env | tail -n1 | cut -d= -f2- || true)"
  ADMIN_PASSWORD="$(grep -E '^STALWART_ADMIN_PASSWORD=' .env | tail -n1 | cut -d= -f2- || true)"
  ADMIN_USER="${ADMIN_USER:-admin}"
fi

if [[ -z "$ADMIN_PASSWORD" ]]; then
  echo "Error: STALWART_ADMIN_PASSWORD not found in .env"
  exit 1
fi

curl -fsS -u "$ADMIN_USER:$ADMIN_PASSWORD" "$API_BASE/$USERNAME" >/tmp/reset-password-before.json
if ! python3 - <<'PY'
import json
from pathlib import Path
p = Path('/tmp/reset-password-before.json')
data = json.loads(p.read_text())
raise SystemExit(0 if 'data' in data else 1)
PY
then
  echo "Error: principal '$USERNAME' not found"
  cat /tmp/reset-password-before.json
  exit 1
fi

PATCH_PAYLOAD="$(python3 - <<PY
import json
print(json.dumps([
  {'action': 'set', 'field': 'secrets', 'value': [${NEW_PASSWORD@Q}]}
]))
PY
)"

curl -fsS -u "$ADMIN_USER:$ADMIN_PASSWORD" \
  -X PATCH "$API_BASE/$USERNAME" \
  -H 'Content-Type: application/json' \
  --data "$PATCH_PAYLOAD" >/tmp/reset-password-response.json

python3 - <<PY
import imaplib, ssl
ctx = ssl._create_unverified_context()
imap = imaplib.IMAP4_SSL('127.0.0.1', 993, ssl_context=ctx)
imap.login(${USERNAME@Q}, ${NEW_PASSWORD@Q})
imap.logout()
print('Password reset verified for:', ${USERNAME@Q})
PY

echo "API response:"
cat /tmp/reset-password-response.json
