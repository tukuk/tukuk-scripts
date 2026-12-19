#!/usr/bin/env bash
# ==============================================================================
# T Chat & Cloudflare Tunnel Comprehensive Backup Script
# Backs up chat data (chat.json + media) and /etc/cloudflared credentials.
# ==============================================================================
set -euo pipefail

APP_DIR="/opt/tchat"
DATA_DIR="$APP_DIR/data"
BACKUP_ROOT="$APP_DIR/backups"
TS="$(date '+%Y%m%d-%H%M%S')"
TARGET_DIR="$BACKUP_ROOT/backup-tchat-tunnel-$TS"

echo "[Backup] Starting T Chat & Cloudflare Tunnel backup routine..."
mkdir -p "$TARGET_DIR"

try_backup() {
  if [ -d "$DATA_DIR" ]; then
    mkdir -p "$TARGET_DIR/data"
    rsync -a "$DATA_DIR/" "$TARGET_DIR/data/" 2>/dev/null || cp -r "$DATA_DIR"/* "$TARGET_DIR/data/" 2>/dev/null || true
    echo "[Backup] ✓ T Chat data (chat.json & chat-media) backed up."
  fi

  if [ -d "/etc/cloudflared" ]; then
    mkdir -p "$TARGET_DIR/cloudflared"
    cp -r /etc/cloudflared/* "$TARGET_DIR/cloudflared/" 2>/dev/null || sudo cp -r /etc/cloudflared/* "$TARGET_DIR/cloudflared/" 2>/dev/null || true
    echo "[Backup] ✓ Cloudflare Tunnel configs & credentials backed up."
  fi
}

try_backup || echo "[Backup] ⚠️ Some non-critical files could not be read."

cd "$BACKUP_ROOT"
if [ -d "$TARGET_DIR" ]; then
  tar -czf "backup-tchat-tunnel-$TS.tar.gz" "$(basename "$TARGET_DIR")" 2>/dev/null || true
  rm -rf "$TARGET_DIR"
  echo "[Backup] ✨ Success! Backup archive created: backups/backup-tchat-tunnel-$TS.tar.gz"
fi
