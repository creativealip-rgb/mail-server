#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_DIR="${BASE_DIR}/backups/${STAMP}"

mkdir -p "$OUT_DIR"

cp -R "${BASE_DIR}/stalwart" "$OUT_DIR/"
cp -R "${BASE_DIR}/snappymail" "$OUT_DIR/"
cp "${BASE_DIR}/docker-compose.yml" "$OUT_DIR/"
cp "${BASE_DIR}/README.md" "$OUT_DIR/"
cp -R "${BASE_DIR}/docs" "$OUT_DIR/"
cp -R "${BASE_DIR}/scripts" "$OUT_DIR/"

if [[ -f "${BASE_DIR}/.env" ]]; then
  cp "${BASE_DIR}/.env" "$OUT_DIR/.env"
fi

echo "Backup created at: $OUT_DIR"
