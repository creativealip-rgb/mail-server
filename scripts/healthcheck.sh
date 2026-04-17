#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$BASE_DIR"

MAIL_HOSTNAME="mail.nggawe.web.id"
if [[ -f .env ]]; then
  MAIL_HOSTNAME="$(grep -E '^MAIL_HOSTNAME=' .env | tail -n1 | cut -d= -f2- || true)"
  MAIL_HOSTNAME="${MAIL_HOSTNAME:-mail.nggawe.web.id}"
fi

pass() { printf '[PASS] %s\n' "$1"; }
fail() { printf '[FAIL] %s\n' "$1"; }
section() { printf '\n== %s ==\n' "$1"; }

section "docker compose ps"
docker compose ps

section "HTTP endpoints"
if curl -fsSI --max-time 10 http://127.0.0.1:8889 >/tmp/private-mail-webmail.head; then
  pass "Direct SnappyMail reachable on :8889"
else
  fail "Direct SnappyMail unreachable on :8889"
fi
cat /tmp/private-mail-webmail.head

if curl -fsSI --max-time 10 http://127.0.0.1:8081 >/tmp/private-mail-caddy.head; then
  pass "Local Caddy HTTP reachable on :8081"
else
  fail "Local Caddy HTTP unreachable on :8081"
fi
cat /tmp/private-mail-caddy.head

if curl -fsSI --max-time 10 "https://${MAIL_HOSTNAME}" >/tmp/private-mail-public.head; then
  pass "Public webmail reachable on https://${MAIL_HOSTNAME}"
else
  fail "Public webmail unreachable on https://${MAIL_HOSTNAME}"
fi
cat /tmp/private-mail-public.head

if curl -fsSI --max-time 10 http://127.0.0.1:8080 >/tmp/private-mail-admin.head; then
  pass "Stalwart admin reachable on :8080"
else
  fail "Stalwart admin unreachable on :8080"
fi
cat /tmp/private-mail-admin.head

section "TLS certificates"
for target in 465 993; do
  if echo | openssl s_client -connect "${MAIL_HOSTNAME}:${target}" -servername "$MAIL_HOSTNAME" 2>/dev/null | openssl x509 -noout -subject -issuer -dates >"/tmp/tls-${target}.txt"; then
    pass "TLS certificate readable on ${MAIL_HOSTNAME}:${target}"
    cat "/tmp/tls-${target}.txt"
  else
    fail "TLS certificate check failed on ${MAIL_HOSTNAME}:${target}"
  fi
  echo
 done

section "DNS mail records"
for name in "$MAIL_HOSTNAME" "$MAIL_HOSTNAME" "nggawe.web.id" "_dmarc.nggawe.web.id" "202604r._domainkey.nggawe.web.id" "202604e._domainkey.nggawe.web.id"; do
  :
done
printf 'A %s ->\n' "$MAIL_HOSTNAME"
dig +short A "$MAIL_HOSTNAME" || true
printf '\nMX nggawe.web.id ->\n'
dig +short MX nggawe.web.id || true
printf '\nTXT nggawe.web.id ->\n'
dig +short TXT nggawe.web.id || true
printf '\nTXT _dmarc.nggawe.web.id ->\n'
dig +short TXT _dmarc.nggawe.web.id || true
printf '\nTXT 202604r._domainkey.nggawe.web.id ->\n'
dig +short TXT 202604r._domainkey.nggawe.web.id || true
printf '\nTXT 202604e._domainkey.nggawe.web.id ->\n'
dig +short TXT 202604e._domainkey.nggawe.web.id || true

section "SnappyMail storage permission repair/check"
bash "$BASE_DIR/scripts/fix-snappymail-storage-perms.sh" >/tmp/snappymail-perms-check.log 2>&1 || true
tail -n 20 /tmp/snappymail-perms-check.log || true

section "Local mail smoke test"
bash "$BASE_DIR/scripts/test-mail-flow.sh"

section "Recent Stalwart logs"
docker compose logs --tail=30 stalwart
