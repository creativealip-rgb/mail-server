#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$BASE_DIR/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Missing .env file at $ENV_FILE"
  exit 1
fi

relay_host="$(grep -E '^RELAY_HOST=' "$ENV_FILE" | cut -d= -f2- || true)"
relay_port="$(grep -E '^RELAY_PORT=' "$ENV_FILE" | cut -d= -f2- || true)"
relay_tls="$(grep -E '^RELAY_TLS_IMPLICIT=' "$ENV_FILE" | cut -d= -f2- || true)"
relay_user="$(grep -E '^RELAY_USERNAME=' "$ENV_FILE" | cut -d= -f2- || true)"
relay_pass="$(grep -E '^RELAY_PASSWORD=' "$ENV_FILE" | cut -d= -f2- || true)"
relay_provider="$(grep -E '^RELAY_PROVIDER=' "$ENV_FILE" | cut -d= -f2- || true)"

if [[ -z "$relay_host" || -z "$relay_port" || -z "$relay_user" || -z "$relay_pass" ]]; then
  echo "Missing required relay settings in .env"
  echo "Required: RELAY_HOST, RELAY_PORT, RELAY_USERNAME, RELAY_PASSWORD"
  exit 1
fi

cat <<EOF
# provider: ${relay_provider:-custom}
[queue.strategy]
route = "'relay-out'"

[queue.route."relay-out"]
type = "relay"
address = "$relay_host"
port = $relay_port
protocol = "smtp"
auth.username = "$relay_user"
auth.secret = "$relay_pass"

[queue.route."relay-out".tls]
implicit = ${relay_tls:-false}
allow-invalid-certs = false
EOF
