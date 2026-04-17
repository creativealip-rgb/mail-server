#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
STORAGE_ROOT="$BASE_DIR/snappymail/data/_data_/_default_/storage"

if [[ ! -d "$STORAGE_ROOT" ]]; then
  echo "Storage root not found: $STORAGE_ROOT"
  exit 1
fi

find "$STORAGE_ROOT" -type d -exec chown 82:82 {} +
find "$STORAGE_ROOT" -type f -exec chown 82:82 {} +

find "$STORAGE_ROOT" -type d -exec chmod 750 {} +
find "$STORAGE_ROOT" -type f -exec chmod 640 {} +

find "$STORAGE_ROOT" -mindepth 2 -maxdepth 2 -type d | while read -r userdir; do
  mkdir -p "$userdir/.sessions" "$userdir/.pgp" "$userdir/.gnupg" "$userdir/.smime"
  chown -R 82:82 "$userdir"
  chmod 700 "$userdir" "$userdir/.sessions" "$userdir/.pgp" "$userdir/.gnupg" "$userdir/.smime"

  [[ -f "$userdir/identities" ]] && chmod 644 "$userdir/identities"
  [[ -f "$userdir/settings" ]] && chmod 600 "$userdir/settings"
  [[ -f "$userdir/settings_local" ]] && chmod 600 "$userdir/settings_local"
done

echo "SnappyMail storage permissions repaired under: $STORAGE_ROOT"
find "$STORAGE_ROOT" -maxdepth 3 -printf '%M %u:%g %p\n' | sed -n '1,80p'
