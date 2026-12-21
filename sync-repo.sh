#!/usr/bin/env bash
# Universal Git SSH Sync Script for Tchat and Tukuk-os
# Usage: ./sync-repo.sh /path/to/repo [commit_message]

REPO_PATH="${1:-.}"
COMMIT_MSG="${2:-auto-sync: update repository [$(date '+%Y-%m-%d %H:%M:%S')]}"

echo "===================================="
echo "🚀 Syncing repository at: $REPO_PATH"
echo "===================================="

cd "$REPO_PATH" || { echo "✗ Ralat: Direktori $REPO_PATH tidak wujud"; exit 1; }

echo "1. Git status:"
git status --short

echo "2. Pulling latest changes (git pull --rebase origin main)..."
git pull --rebase origin main || git pull --rebase origin master || echo "⚠ Pull warning / skipped"

echo "3. Staging changes (git add -A)..."
git add -A

echo "4. Committing changes..."
git commit -m "$COMMIT_MSG" || echo "ℹ Tiada perubahan baharu untuk dikomit."

echo "5. Pushing to GitHub (git push origin main/master)..."
git push origin main || git push origin master

if [ $? -eq 0 ]; then
  echo "✅ Penyegerakan repositori BERJAYA!"
else
  echo "✗ Ralat semasa menolak ke GitHub."
  exit 1
fi
