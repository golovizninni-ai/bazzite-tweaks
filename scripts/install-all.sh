#!/bin/bash
# Всё в одном: sleep, wake-only, re-enum, hotkey→Game Mode, (на Deck 44/45 — InputPlumber).
#
#   sudo ./scripts/install-all.sh
#   sudo ./scripts/install-all.sh --dry-run
#   sudo ./scripts/install-all.sh --no-44
#   sudo ./scripts/install-all.sh --force-44
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DRY_RUN=0
NO_44=0
FORCE_44=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --no-44) NO_44=1 ;;
    --force-44) FORCE_44=1 ;;
    -h|--help)
      sed -n '2,10p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Запустите через sudo: sudo $0" >&2
  exit 1
fi

REAL_USER="${SUDO_USER:-}"
if [[ -z "$REAL_USER" || "$REAL_USER" == "root" ]]; then
  REAL_USER="$(logname 2>/dev/null || true)"
fi
if [[ -z "$REAL_USER" || "$REAL_USER" == "root" ]]; then
  echo "Не удалось определить обычного пользователя (SUDO_USER)." >&2
  exit 1
fi
USER_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
USER_UID="$(id -u "$REAL_USER")"
RUNTIME_DIR="/run/user/${USER_UID}"

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "DRY: $*"
  else
    "$@"
  fi
}

run_user() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "DRY(user $REAL_USER): $*"
  else
    sudo -u "$REAL_USER" -H \
      env HOME="$USER_HOME" XDG_RUNTIME_DIR="$RUNTIME_DIR" \
      DBUS_SESSION_BUS_ADDRESS="unix:path=${RUNTIME_DIR}/bus" \
      "$@"
  fi
}

detect_need_44() {
  [[ "$FORCE_44" -eq 1 ]] && return 0
  [[ "$NO_44" -eq 1 ]] && return 1
  local fedora=""
  if [[ -f /usr/share/ublue-os/image-info.json ]]; then
    fedora="$(jq -r '."fedora-version" // .fedora_version // empty' /usr/share/ublue-os/image-info.json 2>/dev/null || true)"
  fi
  [[ "$fedora" == "44" || "$fedora" == "45" ]] && return 0
  command -v steamosctl >/dev/null 2>&1 && return 0
  systemctl list-unit-files inputplumber.service >/dev/null 2>&1 && return 0
  return 1
}

echo "=========================================="
echo " bazzite-tweaks — install ALL"
echo " User: $REAL_USER  Home: $USER_HOME"
echo "=========================================="
echo ""

[[ -x "$ROOT/scripts/8bitdo-detect-bazzite.sh" ]] && bash "$ROOT/scripts/8bitdo-detect-bazzite.sh" || true
echo ""

NEED_44=0
if detect_need_44; then
  NEED_44=1
  echo ">>> Стек Deck 44/45 / steamosctl / InputPlumber — поставим слой 44/45"
else
  echo ">>> Pre-44 — слой InputPlumber пропустим, switch wrapper всё равно поставим"
fi
echo ""

echo "=== [1/6] Sleep / dock hooks ==="
run bash "$ROOT/scripts/install-sleep.sh"
echo ""

echo "=== [2/6] USB wake only 8BitDo ==="
run bash "$ROOT/scripts/install-wakeup-only-dongle.sh"
echo ""

echo "=== [3/6] D-Input USB re-enum ==="
run bash "$ROOT/scripts/install-reenum.sh"
echo ""

echo "=== [4/6] hidraw permissions ==="
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "DRY: 71-8bitdo-u2w.rules"
else
  install -m 0644 "$ROOT/udev/71-8bitdo-u2w.rules" /etc/udev/rules.d/71-8bitdo-u2w.rules
  udevadm control --reload
  udevadm trigger --subsystem-match=hidraw || true
  echo "Installed 71-8bitdo-u2w.rules"
fi
echo ""

echo "=== [5/6] Game Mode hotkey ==="
run bash "$ROOT/scripts/install-gamemode-hotkey-udev.sh"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "DRY(user): install gamemode hotkey"
else
  run_user bash "$ROOT/scripts/install-gamemode-hotkey.sh"
fi
echo ""

echo "=== [6/6] Bazzite Deck 44/45 / switch wrapper ==="
if [[ "$NEED_44" -eq 1 ]]; then
  run bash "$ROOT/scripts/install-bazzite44.sh"
else
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "DRY: 8bitdo-switch-gamemode"
  else
    install -m 0755 "$ROOT/scripts/8bitdo-switch-gamemode.sh" /usr/local/bin/8bitdo-switch-gamemode
    echo "Installed /usr/local/bin/8bitdo-switch-gamemode"
  fi
fi
echo ""

if [[ "$DRY_RUN" -eq 0 && -x /usr/local/bin/8bitdo-gamemode-chmod-evdev.sh ]]; then
  /usr/local/bin/8bitdo-gamemode-chmod-evdev.sh || true
fi

echo "=========================================="
echo " Готово. Рекомендуется reboot."
echo "=========================================="
echo ""
echo "Опционально (HTPC Desktop-first):"
echo "  sudo $ROOT/scripts/fix-desktop-autologin.sh"
echo "  sudo -u $REAL_USER $ROOT/scripts/install-gamemode-desktop-shortcuts.sh"
echo ""
echo "Smoke-test: wake геймпадом; B+Home D-Input; Start+Select+LB+RB / +LT+RT"
echo "Снятие: sudo $ROOT/scripts/uninstall-all.sh"
