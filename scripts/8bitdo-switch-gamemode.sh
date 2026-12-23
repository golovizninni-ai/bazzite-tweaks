#!/bin/bash
# Переход в Game Mode как ярлыки GameMode (Monitor) / GameMode (TV):
#   1) обновляем OUTPUT_CONNECTOR в ~/.config/environment.d/10-gamescope-session.conf
#      (остальные ключи файла сохраняем, например XKB_DEFAULT_LAYOUT)
#   2) steamosctl switch-to-game-mode (как /usr/bin/return-to-gamemode на 45.20261221)
#
# Usage:
#   8bitdo-switch-gamemode monitor   # DP-1 (по умолчанию)
#   8bitdo-switch-gamemode tv        # DP-3
#   8bitdo-switch-gamemode           # без смены OUTPUT (только switch / fallback)
set -euo pipefail

MODE="${1:-}"
CFG="${HOME}/.config/8bitdo/gamemode.conf"
ENV_FILE="${HOME}/.config/environment.d/10-gamescope-session.conf"
MONITOR_CONNECTOR="DP-1"
TV_CONNECTOR="DP-3"

log() {
  echo "8bitdo-switch-gamemode: $*" >&2
  logger -t 8bitdo-switch-gamemode -- "$*" 2>/dev/null || true
}

if [[ -f "$CFG" ]]; then
  # shellcheck disable=SC1090
  while IFS='=' read -r key val; do
    [[ "$key" =~ ^[[:space:]]*# ]] && continue
    key="$(echo "$key" | tr -d '[:space:]')"
    val="$(echo "$val" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    case "$key" in
      monitor_connector) MONITOR_CONNECTOR="$val" ;;
      tv_connector) TV_CONNECTOR="$val" ;;
      env_file)
        ENV_FILE="${val/#\~/$HOME}"
        ;;
    esac
  done < <(grep -E '^(monitor_connector|tv_connector|env_file)=' "$CFG" 2>/dev/null || true)
fi

write_connector() {
  local connector="$1"
  local dir tmp
  dir="$(dirname "$ENV_FILE")"
  mkdir -p "$dir"
  tmp="$(mktemp "${dir}/.10-gamescope-session.conf.XXXXXX")"
  if [[ -f "$ENV_FILE" ]]; then
    grep -vE '^[[:space:]]*OUTPUT_CONNECTOR=' "$ENV_FILE" >"$tmp" || true
  fi
  printf "OUTPUT_CONNECTOR=%s\n" "$connector" >>"$tmp"
  mv "$tmp" "$ENV_FILE"
  log "updated $ENV_FILE → OUTPUT_CONNECTOR=$connector (kept other keys)"
}

start_gamemode() {
  # Как ярлыки и /usr/bin/return-to-gamemode на Bazzite 45.20261221
  if command -v steamosctl >/dev/null 2>&1; then
    log "steamosctl switch-to-game-mode"
    if steamosctl switch-to-game-mode; then
      log "steamosctl switch-to-game-mode OK"
      return 0
    fi
    log "steamosctl switch-to-game-mode FAILED, trying fallbacks"
  fi
  if systemctl cat return-to-gamemode.service >/dev/null 2>&1; then
    log "fallback: systemctl start return-to-gamemode.service"
    if systemctl start return-to-gamemode.service; then
      log "return-to-gamemode.service started OK"
      systemctl --no-pager -l status return-to-gamemode.service 2>&1 | head -20 | while read -r line; do
        log "status: $line"
      done || true
      return 0
    fi
    log "systemctl start FAILED: $(systemctl --no-pager -l status return-to-gamemode.service 2>&1 | tail -5)"
  fi
  if systemctl --user cat return-to-gamemode.service >/dev/null 2>&1; then
    log "fallback: systemctl --user start return-to-gamemode.service"
    systemctl --user start return-to-gamemode.service
    return 0
  fi
  if [[ -x /usr/bin/return-to-gamemode ]]; then
    log "fallback: /usr/bin/return-to-gamemode"
    /usr/bin/return-to-gamemode
    return 0
  fi
  if [[ -x /usr/bin/steamos-session-select ]]; then
    log "fallback: steamos-session-select gamescope"
    /usr/bin/steamos-session-select gamescope
    return 0
  fi
  log "ERROR: steamosctl / return-to-gamemode.service / return-to-gamemode not found"
  return 1
}

case "$MODE" in
  monitor|mon|dp-1|DP-1)
    write_connector "$MONITOR_CONNECTOR"
    ;;
  tv|TV|dp-3|DP-3)
    write_connector "$TV_CONNECTOR"
    ;;
  ""|default|none)
    log "no OUTPUT_CONNECTOR change"
    ;;
  *)
    log "unknown mode '$MODE' (use: monitor | tv)"
    exit 2
    ;;
esac

start_gamemode
