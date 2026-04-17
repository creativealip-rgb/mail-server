#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <email>"
  exit 1
fi

EMAIL="$1"

echo "[TODO] Suspend mailbox user: ${EMAIL}"
echo "This is a placeholder script. Wire it to Stalwart admin/API or CLI after final deployment decisions."
