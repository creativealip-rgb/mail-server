#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <backup-dir>"
  exit 1
fi

BACKUP_DIR="$1"
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "[WARN] This script is a starter placeholder. Review before production restore."
echo "Would restore from: ${BACKUP_DIR}"
echo "Target base dir: ${BASE_DIR}"
