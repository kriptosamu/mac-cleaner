#!/bin/bash

# ─────────────────────────────────────────────
#  mac-cleaner — github.com/kriptosamu/mac-cleaner
#  Free up space. No apps. No BS.
# ─────────────────────────────────────────────

VERSION="1.0.0"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[0;37m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

# ─── Helpers ──────────────────────────────────

get_size() {
  du -sh "$1" 2>/dev/null | cut -f1
}

freed=0

print_header() {
  clear
  echo
  echo -e "  ${BOLD}${WHITE}mac-cleaner${RESET} ${DIM}v${VERSION}${RESET}"
  echo -e "  ${DIM}──────────────────────────────${RESET}"
  echo
}

step() {
  local num="$1"
  local total="$2"
  local label="$3"
  echo -e "  ${DIM}[${num}/${total}]${RESET}  ${WHITE}${label}${RESET}"
}

ok() {
  local size="$1"
  if [ -n "$size" ] && [ "$size" != "0B" ]; then
    echo -e "         ${GREEN}✓${RESET}  ${DIM}freed ${size}${RESET}"
  else
    echo -e "         ${GREEN}✓${RESET}  ${DIM}done${RESET}"
  fi
}

skip() {
  echo -e "         ${DIM}–  skipped${RESET}"
}

divider() {
  echo -e "  ${DIM}──────────────────────────────${RESET}"
}

# ─── Sudo upfront ────────────────────────────

request_sudo() {
  echo -e "  ${YELLOW}⚡${RESET}  Some steps need admin access."
  echo -e "  ${DIM}You'll be asked once.${RESET}"
  echo
  sudo -v
  if [ $? -ne 0 ]; then
    echo -e "\n  ${RED}✗${RESET}  Sudo failed. Exiting.\n"
    exit 1
  fi
  # Keep sudo alive
  while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
  echo
}

# ─── Steps ───────────────────────────────────

clean_user_cache() {
  step 1 8 "User cache"
  SIZE=$(get_size ~/Library/Caches)
  rm -rf ~/Library/Caches/* 2>/dev/null
  ok "$SIZE"
}

clean_app_logs() {
  step 2 8 "App logs"
  SIZE=$(get_size ~/Library/Logs)
  rm -rf ~/Library/Logs/* 2>/dev/null
  ok "$SIZE"
}

clean_system_logs() {
  step 3 8 "System logs"
  sudo rm -rf /private/var/log/asl/*.asl 2>/dev/null
  sudo rm -rf /Library/Logs/* 2>/dev/null
  ok ""
}

clean_temp() {
  step 4 8 "Temp files"
  SIZE=$(get_size /private/var/tmp)
  sudo rm -rf /private/var/tmp/* 2>/dev/null
  rm -rf /tmp/* 2>/dev/null
  ok "$SIZE"
}

flush_dns() {
  step 5 8 "DNS cache"
  sudo dscacheutil -flushcache 2>/dev/null
  sudo killall -HUP mDNSResponder 2>/dev/null
  ok ""
}

empty_trash() {
  step 6 8 "Trash"
  SIZE=$(get_size ~/.Trash)
  rm -rf ~/.Trash/* 2>/dev/null
  ok "$SIZE"
}

clean_quicklook() {
  step 7 8 "QuickLook cache"
  qlmanage -r cache 2>/dev/null
  ok ""
}

purge_ram() {
  step 8 8 "Inactive RAM"
  sudo purge 2>/dev/null
  ok ""
}

# ─── Summary ─────────────────────────────────

print_summary() {
  echo
  divider
  echo
  echo -e "  ${GREEN}${BOLD}All done.${RESET}"
  echo -e "  ${DIM}Restart your Mac to maximize the effect.${RESET}"
  echo
}

# ─── Main ────────────────────────────────────

main() {
  print_header
  request_sudo
  clean_user_cache
  clean_app_logs
  clean_system_logs
  clean_temp
  flush_dns
  empty_trash
  clean_quicklook
  purge_ram
  print_summary
}

main
