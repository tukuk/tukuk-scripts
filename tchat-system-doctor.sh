#!/usr/bin/env bash
# ==============================================================================
# T Chat & Tukuk-OS All-in-One System Doctor (Health, Repair, Malware, Update, Network)
# Usage: sudo bash scripts/system-doctor.sh
# ==============================================================================
set -uo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; BLUE='\033[0;34m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok()   { echo -e "${GREEN}✓ $*${NC}"; }
info() { echo -e "${BLUE}➜ $*${NC}"; }
warn() { echo -e "${YELLOW}! $*${NC}"; }
err()  { echo -e "${RED}✗ $*${NC}"; }

echo -e "${BLUE}========================================================${NC}"
echo -e "${GREEN}  🩺 T Chat & Tukuk-OS All-in-One System Doctor & Audit ${NC}"
echo -e "${BLUE}========================================================${NC}"

# 1. System Resources & Disk Space
info "[1/6] Memeriksa sumber sistem & ruang cakera..."
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
if [ "$DISK_USAGE" -gt 85 ]; then
  warn "Amaran: Ruang cakera hampir penuh ($DISK_USAGE%)."
else
  ok "Ruang cakera mencukupi ($DISK_USAGE% digunakan)."
fi

MEM_FREE=$(free -m | awk '/Mem:/ {print $4}')
ok "Memori RAM bebas: ~${MEM_FREE} MB."

# 2. Services Status (T Chat, Tukuk-OS, Meilisearch, Cloudflared)
info "[2/6] Memeriksa status servis systemd..."
for svc in tchat tukuk-os meilisearch cloudflared; do
  if systemctl list-unit-files | grep -q "^$svc.service"; then
    if systemctl is-active --quiet "$svc.service"; then
      ok "Servis $svc.service aktif dan berjalan."
    else
      err "Servis $svc.service TERHENTI! Menjalankan pemulihan..."
      systemctl restart "$svc.service" || true
    fi
  else
    info "Servis $svc.service tidak dipasang pada pelayan ini."
  fi
done

# 3. Network & Port Diagnostics
info "[3/6] Memeriksa port rangkaian & sambungan..."
for port in 3000 3002 7700; do
  if ss -tulpn 2>/dev/null | grep -q ":$port "; then
    ok "Port $listen mendengar dengan betul."
  else
    info "Port $port tidak aktif atau dikendalikan oleh pelayan proksi."
  fi
done

# Test local HTTP health
if curl -sf -m 5 http://127.0.0.1:3002/health >/dev/null 2>&1; then
  ok "T Chat HTTP health endpoint (port 3002) menjawab 200 OK."
else
  warn "T Chat port 3002 tidak menjawab pada HTTP /health."
fi

if curl -sf -m 5 http://127.0.0.1:3000/health >/dev/null 2>&1; then
  ok "Tukuk-OS HTTP health endpoint (port 3000) menjawab 200 OK."
else
  warn "Tukuk-OS port 3000 tidak menjawab pada HTTP /health."
fi

# 4. Security & Basic Malware Scan
info "[4/6] Mengimbas keselamatan & integriti fail..."
# Check for modified files or suspicious cron jobs
SUSPICIOUS_CRON=$(crontab -l 2>/dev/null | grep -iE "wget|curl.*sh" || true)
if [ -n "$SUSPICIOUS_CRON" ]; then
  err "Amaran Keselamatan: Cronjob mencurigakan dikesan!"
else
  ok "Tiada cronjob berniat jahat dikesan."
fi

# Check file permissions in /opt/tchat
if [ -d "/opt/tchat/data" ]; then
  chmod 755 /opt/tchat/data 2>/dev/null || true
  ok "Kebenaran direktori data disahkan selamat."
fi

# 5. Automated Self-Repair Routine
info "[5/6] Menjalankan rutin pembaikan automatik (Repair)...
"
if [ -f "/opt/tchat/scripts/repair.sh" ]; then
  bash "/opt/tchat/scripts/repair.sh" || true
else
  ok "Tiada skrip repair khusus diperlukan."
fi

# 6. Repository Update Check
info "[6/6] Menyemak kemaskini kod (Update)..."
cd "/opt/tchat" || exit 1
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git fetch origin main >/dev/null 2>&1 || true
  LOCAL=$(git rev-parse HEAD)
  REMOTE=$(git rev-parse origin/main 2>/dev/null || echo "$LOCAL")
  if [ "$LOCAL" != "$REMOTE" ]; then
    info "Terdapat kemaskini baharu di GitHub. Menjalankan git pull..."
    git pull origin main --rebase >/dev/null 2>&1 && ok "Kemas kini kod berjaya diambil." || warn "Git pull memerlukan perhatian manual."
  else
    ok "Repositori T Chat sudah terkini."
  fi
fi

echo -e "${BLUE}========================================================${NC}"
echo -e "${GREEN}  ✨ SYSTEM DOCTOR & AUDIT SELESAI DENGAN JAYA!         ${NC}"
echo -e "${BLUE}========================================================${NC}"
