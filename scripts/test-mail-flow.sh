#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$BASE_DIR"

MAIL_HOSTNAME="mail.nggawe.web.id"
if [[ -f .env ]]; then
  MAIL_HOSTNAME="$(grep -E '^MAIL_HOSTNAME=' .env | tail -n1 | cut -d= -f2- || true)"
  MAIL_HOSTNAME="${MAIL_HOSTNAME:-mail.nggawe.web.id}"
fi

SMTP_HOST="${SMTP_HOST:-$MAIL_HOSTNAME}"
IMAP_HOST="${IMAP_HOST:-$MAIL_HOSTNAME}"
SMTP_PORT="${SMTP_PORT:-587}"
IMAP_PORT="${IMAP_PORT:-993}"
FROM_LOGIN="${1:-alice}"
FROM_PASSWORD="${2:-AliceLocal123!}"
FROM_EMAIL="${3:-alice@nggawe.web.id}"
TO_LOGIN="${4:-bob}"
TO_PASSWORD="${5:-BobLocal123!}"
TO_EMAIL="${6:-bob@nggawe.web.id}"
SUBJECT="${7:-Internal Mail Smoke $(date +%s)}"
BODY="${8:-Hello from ${FROM_EMAIL} to ${TO_EMAIL}}"

python3 - <<'PY' "$SMTP_HOST" "$SMTP_PORT" "$IMAP_HOST" "$IMAP_PORT" "$FROM_LOGIN" "$FROM_PASSWORD" "$FROM_EMAIL" "$TO_LOGIN" "$TO_PASSWORD" "$TO_EMAIL" "$SUBJECT" "$BODY"
import email
import imaplib
import json
import smtplib
import ssl
import sys
import time

smtp_host, smtp_port, imap_host, imap_port, from_login, from_password, from_email, to_login, to_password, to_email, subject, body = sys.argv[1:]
smtp_port = int(smtp_port)
imap_port = int(imap_port)
ctx = ssl.create_default_context()
result = {
    'smtp_host': smtp_host,
    'smtp_port': smtp_port,
    'imap_host': imap_host,
    'imap_port': imap_port,
}

smtp = smtplib.SMTP(smtp_host, smtp_port, timeout=20)
smtp.ehlo()
smtp.starttls(context=ctx)
smtp.ehlo()
smtp.login(from_login, from_password)
message = f"From: {from_email}\r\nTo: {to_email}\r\nSubject: {subject}\r\n\r\n{body}"
smtp.sendmail(from_email, [to_email], message)
smtp.quit()
result['smtp_send'] = {'from': from_email, 'to': to_email, 'subject': subject}

imap = imaplib.IMAP4_SSL(imap_host, imap_port, ssl_context=ctx)
imap.login(to_login, to_password)
imap.select('INBOX')
for _ in range(20):
    typ, data = imap.search(None, 'SUBJECT', f'"{subject}"')
    ids = data[0].split() if data and data[0] else []
    if ids:
        latest = ids[-1]
        typ, fetched = imap.fetch(latest, '(RFC822)')
        raw = fetched[0][1]
        parsed = email.message_from_bytes(raw)
        payload = parsed.get_payload(decode=True)
        if isinstance(payload, bytes):
            payload = payload.decode(errors='replace')
        dkim_headers = [v for (k, v) in parsed.items() if k.lower() == 'dkim-signature']
        result['imap_receive'] = {
            'message_id': latest.decode(),
            'from': parsed.get('From'),
            'to': parsed.get('To'),
            'subject': parsed.get('Subject'),
            'body': (payload or '').strip(),
            'dkim_signatures': len(dkim_headers),
        }
        break
    time.sleep(1)
else:
    raise SystemExit('Message not found in recipient inbox within timeout')

imap.logout()
print(json.dumps(result, indent=2))
PY
