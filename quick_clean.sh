#!/bin/bash

# ============================================================
# ⚡ Mac Quick Clean
# Author: Girish Jesudas (djdestinycodes)
# Description:
#   Fast, safe daily cache cleaner for macOS.
#   Clears app caches, temp files, DNS cache,
#   npm, pip and Homebrew caches.
#   Never touches passwords, login sessions,
#   cookies or app data.
# Usage:
#   chmod +x quick_clean.sh
#   ./quick_clean.sh
# ============================================================

# ── Colours ─────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Helpers ──────────────────────────────────────────────────
ok()      { echo -e "${GREEN}  ✅ $1${RESET}"; }
warn()    { echo -e "${YELLOW}  ⚠️  $1${RESET}"; }
info()    { echo -e "${CYAN}  ➜  $1${RESET}"; }
err()     { echo -e "${RED}  ❌ $1${RESET}"; }
section() { echo -e "\n${BOLD}$1${RESET}"; echo "  ────────────────────────────────"; }

# ── Disk space helper ────────────────────────────────────────
free_space() {
  df -h / | awk 'NR==2 {print $4}'
}

# ── Banner ───────────────────────────────────────────────────
clear 2>/dev/null || true
echo -e "${BOLD}${CYAN}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║      ⚡ Mac Quick Clean              ║"
echo "  ║      by djdestinycodes              ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${RESET}"
echo -e "  This will clean:\n"
echo "    🗂️  App caches (~/Library/Caches)"
echo "    🗂️  System caches (/Library/Caches)"
echo "    🗂️  Temp files (/private/tmp)"
echo "    🌐  DNS cache"
echo "    📦  npm cache (if installed)"
echo "    🐍  pip cache (if installed)"
echo "    🍺  Homebrew cache (if installed)"
echo ""
echo -e "  This will ${BOLD}NEVER${RESET} touch:\n"
echo "    🔒  Keychains & passwords"
echo "    🍪  Browser cookies & login sessions"
echo "    ⚙️   App preferences & settings"
echo "    💾  Application Support data"
echo ""

# ── Confirm ──────────────────────────────────────────────────
read -p "  Ready to clean? [y/N]: " confirm
if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
  echo -e "\n  ${YELLOW}Cancelled.${RESET}\n"
  exit 0
fi

echo ""

# ── Sudo upfront ─────────────────────────────────────────────
info "Requesting sudo access (needed for system caches & DNS)..."
sudo -v || { err "Failed to get sudo access. Exiting."; exit 1; }

# Keep sudo alive silently for duration of script
(while true; do sudo -n true; sleep 50; done) &>/dev/null &
SUDO_PID=$!

# ── Snapshot before ──────────────────────────────────────────
BEFORE=$(free_space)

# ════════════════════════════════════════════════════════════
section "1/6  App Caches  ~/Library/Caches"
# ════════════════════════════════════════════════════════════
APP_CACHE="$HOME/Library/Caches"
if [ -d "$APP_CACHE" ]; then
  deleted=0
  failed=0
  for dir in "$APP_CACHE"/*/; do
    if [ -d "$dir" ]; then
      rm -rf "${dir}"* 2>/dev/null && ((deleted++)) || ((failed++))
    fi
  done
  ok "Cleared $deleted app cache folders"
  [ "$failed" -gt 0 ] && warn "$failed folders skipped (locked or protected)"
else
  warn "App cache directory not found — skipping"
fi

# ════════════════════════════════════════════════════════════
section "2/6  System Caches  /Library/Caches"
# ════════════════════════════════════════════════════════════
SYS_CACHE="/Library/Caches"
if [ -d "$SYS_CACHE" ]; then
  deleted=0
  failed=0
  for dir in "$SYS_CACHE"/*/; do
    if [ -d "$dir" ]; then
      sudo rm -rf "${dir}"* 2>/dev/null && ((deleted++)) || ((failed++))
    fi
  done
  ok "Cleared $deleted system cache folders"
  [ "$failed" -gt 0 ] && warn "$failed folders skipped (SIP protected)"
else
  warn "System cache directory not found — skipping"
fi

# ════════════════════════════════════════════════════════════
section "3/6  Temp Files  /private/tmp"
# ════════════════════════════════════════════════════════════
info "Clearing /private/tmp..."
sudo rm -rf /private/tmp/* 2>/dev/null \
  && ok "Temp files cleared" \
  || warn "Some temp files could not be removed (in use)"

info "Clearing macOS var folders cache..."
sudo rm -rf /private/var/folders/*/*/C/* 2>/dev/null \
  && ok "Var cache cleared" \
  || warn "Some var cache files skipped"

# ════════════════════════════════════════════════════════════
section "4/6  DNS Cache"
# ════════════════════════════════════════════════════════════
info "Flushing DNS cache..."
if sudo dscacheutil -flushcache 2>/dev/null && sudo killall -HUP mDNSResponder 2>/dev/null; then
  ok "DNS cache flushed"
else
  warn "DNS flush failed — may need manual restart"
fi

# ════════════════════════════════════════════════════════════
section "5/6  npm Cache"
# ════════════════════════════════════════════════════════════
if command -v npm &>/dev/null; then
  info "Cleaning npm cache..."
  npm cache clean --force 2>/dev/null \
    && ok "npm cache cleared" \
    || warn "npm cache clean failed"
else
  info "npm not found — skipping"
fi

# ════════════════════════════════════════════════════════════
section "6/6  pip & Homebrew Cache"
# ════════════════════════════════════════════════════════════
if command -v pip3 &>/dev/null; then
  info "Purging pip cache..."
  pip3 cache purge 2>/dev/null \
    && ok "pip cache cleared" \
    || warn "pip cache purge failed"
elif command -v pip &>/dev/null; then
  info "Purging pip cache..."
  pip cache purge 2>/dev/null \
    && ok "pip cache cleared" \
    || warn "pip cache purge failed"
else
  info "pip not found — skipping"
fi

if command -v brew &>/dev/null; then
  info "Cleaning Homebrew cache..."
  # Disable auto-update and analytics, run cleanup quietly
  export HOMEBREW_NO_AUTO_UPDATE=1
  export HOMEBREW_NO_INSTALL_UPGRADE=1
  export HOMEBREW_NO_ANALYTICS=1
  export HOMEBREW_NO_GITHUB_API=1
  brew cleanup --prune=all 2>/dev/null | grep -v 'JSON API' | grep -v 'Downloaded'
  ok "Homebrew cache cleared"
else
  info "Homebrew not found — skipping"
fi

# ── Kill sudo keep-alive cleanly ─────────────────────────────
kill "$SUDO_PID" 2>/dev/null
wait "$SUDO_PID" 2>/dev/null

# ── Snapshot after ───────────────────────────────────────────
AFTER=$(free_space)

# ── Summary ──────────────────────────────────────────────────
echo ""
echo -e "${BOLD}${GREEN}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║         ✅ Clean Complete!           ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${RESET}"
echo -e "  💾 Disk space before : ${BOLD}$BEFORE${RESET}"
echo -e "  💾 Disk space after  : ${BOLD}${GREEN}$AFTER${RESET}"
echo ""
echo -e "  ${CYAN}Tip: Run this daily for best results.${RESET}"
echo ""

exit 0
