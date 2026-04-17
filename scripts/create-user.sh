#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$BASE_DIR"

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <username> <password> [display-name] [domain]"
  exit 1
fi

USERNAME="$1"
PASSWORD="$2"
DISPLAY_NAME="${3:-$1}"
DOMAIN="${4:-}"

if [[ ! "$USERNAME" =~ ^[A-Za-z0-9._-]+$ ]]; then
  echo "Error: username may only contain letters, numbers, dot, underscore, and dash"
  exit 1
fi

DEFAULT_DOMAIN="$(python3 - <<'PY'
from pathlib import Path
import re
p = Path('/root/private-mail-starter/snappymail/data/_data_/_default_/configs/application.ini')
text = p.read_text()
m = re.search(r'^default_domain\s*=\s*"([^"]+)"', text, re.M)
print(m.group(1) if m else 'nggawe.web.id')
PY
)"
DOMAIN="${DOMAIN:-$DEFAULT_DOMAIN}"
EMAIL="${USERNAME}@${DOMAIN}"
API_BASE="http://127.0.0.1:8080/api/principal"
ADMIN_USER="${STALWART_ADMIN_USER:-admin}"
ADMIN_PASSWORD="${STALWART_ADMIN_PASSWORD:-}"
STORAGE_DIR="$BASE_DIR/snappymail/data/_data_/_default_/storage/$DOMAIN/$USERNAME"

if [[ -f .env ]]; then
  ADMIN_USER="$(grep -E '^STALWART_ADMIN_USER=' .env | tail -n1 | cut -d= -f2- || true)"
  ADMIN_PASSWORD="$(grep -E '^STALWART_ADMIN_PASSWORD=' .env | tail -n1 | cut -d= -f2- || true)"
  ADMIN_USER="${ADMIN_USER:-admin}"
fi

if [[ -z "$ADMIN_PASSWORD" ]]; then
  echo "Error: STALWART_ADMIN_PASSWORD not found in .env"
  exit 1
fi

curl -fsS -u "$ADMIN_USER:$ADMIN_PASSWORD" "$API_BASE/$USERNAME" >/tmp/create-user-existing.json 2>/dev/null || true
if python3 - <<'PY'
import json
from pathlib import Path
p = Path('/tmp/create-user-existing.json')
try:
    data = json.loads(p.read_text())
except Exception:
    raise SystemExit(1)
raise SystemExit(0 if 'data' in data else 1)
PY
then
  echo "Error: principal '$USERNAME' already exists"
  cat /tmp/create-user-existing.json
  exit 1
fi

CREATE_PAYLOAD="$(python3 - <<PY
import json
print(json.dumps({
  'type': 'individual',
  'name': ${USERNAME@Q},
  'description': ${DISPLAY_NAME@Q},
  'roles': ['user'],
  'emails': [${EMAIL@Q}],
  'quota': 0,
  'secrets': [${PASSWORD@Q}],
}))
PY
)"

curl -fsS -u "$ADMIN_USER:$ADMIN_PASSWORD" \
  -X POST "$API_BASE" \
  -H 'Content-Type: application/json' \
  --data "$CREATE_PAYLOAD" >/tmp/create-user-response.json

mkdir -p "$STORAGE_DIR/.sessions" "$STORAGE_DIR/.pgp" "$STORAGE_DIR/.gnupg" "$STORAGE_DIR/.smime"
python3 - <<PY
from pathlib import Path
import json
base = Path(${STORAGE_DIR@Q})
(base / 'settings').write_text('{"Resizer5Width":448,"Resizer4Width":200}\n')
(base / 'settings_local').write_text('{"SentFolder":"","DraftsFolder":"","JunkFolder":"","TrashFolder":"","ArchiveFolder":""}\n')
(base / 'identities').write_text(json.dumps({
    '---': {
        'Id': '',
        'Label': ${DISPLAY_NAME@Q},
        'Email': ${EMAIL@Q},
        'Name': ${DISPLAY_NAME@Q},
        'ReplyTo': '',
        'Bcc': '',
        'Signature': '',
        'SignatureInsertBefore': False,
        'sentFolder': '',
        'pgpEncrypt': False,
        'pgpSign': False,
        'smimeKey': '',
        'smimeCertificate': '',
    }
}) + '\n')
PY

chown -R 82:82 "$STORAGE_DIR"
chmod 700 "$STORAGE_DIR" "$STORAGE_DIR/.sessions" "$STORAGE_DIR/.pgp" "$STORAGE_DIR/.gnupg" "$STORAGE_DIR/.smime"
chmod 600 "$STORAGE_DIR/settings" "$STORAGE_DIR/settings_local"
chmod 644 "$STORAGE_DIR/identities"

python3 - <<PY
import imaplib, ssl
ctx = ssl._create_unverified_context()
imap = imaplib.IMAP4_SSL('127.0.0.1', 993, ssl_context=ctx)
imap.login(${USERNAME@Q}, ${PASSWORD@Q})
imap.logout()
print('Created and verified:', ${EMAIL@Q})
PY

echo "API response:"
cat /tmp/create-user-response.json
