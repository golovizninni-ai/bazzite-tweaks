#!/bin/bash
# Установка совместимости Bazzite Deck 44/45: InputPlumber ignore + switch-gamemode.
#
#   sudo ./scripts/install-bazzite44.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Запустите через sudo: sudo $0" >&2
  exit 1
fi

REAL_USER="${SUDO_USER:-}"
if [[ -z "$REAL_USER" || "$REAL_USER" == "root" ]]; then
  REAL_USER="$(logname 2>/dev/null || true)"
fi
USER_HOME=""
if [[ -n "$REAL_USER" && "$REAL_USER" != "root" ]]; then
  USER_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
fi
if [[ -z "$USER_HOME" || ! -d "$USER_HOME" ]]; then
  echo "Не удалось определить домашний каталог пользователя" >&2
  exit 1
fi

echo "=== Bazzite version hint ==="
if [[ -f /usr/share/ublue-os/image-info.json ]]; then
  jq -r '"\(.["image-name"] // .image_name // "?") fedora=\(.["fedora-version"] // .fedora_version // "?")"' \
    /usr/share/ublue-os/image-info.json 2>/dev/null || cat /usr/share/ublue-os/image-info.json
fi
echo ""

if command -v inputplumber >/dev/null 2>&1 || systemctl list-unit-files inputplumber.service >/dev/null 2>&1; then
  install -d /etc/inputplumber/devices.d
  install -m 0644 "$ROOT/inputplumber/19-custom-2dc8_6012.yaml" \
    /etc/inputplumber/devices.d/19-custom-2dc8_6012.yaml
  install -m 0644 "$ROOT/inputplumber/19-custom-2dc8_310b.yaml" \
    /etc/inputplumber/devices.d/19-custom-2dc8_310b.yaml
  echo "Installed InputPlumber ignore for 2dc8:6012 (evdev+hidraw) and 2dc8:310b (evdev)"
  systemctl try-reload-or-restart inputplumber.service 2>/dev/null || true
else
  echo "InputPlumber не найден — ignore YAML пропущен"
fi

install -m 0755 "$ROOT/scripts/8bitdo-switch-gamemode.sh" /usr/local/bin/8bitdo-switch-gamemode
echo "Installed /usr/local/bin/8bitdo-switch-gamemode"

CFG_DIR="$USER_HOME/.config/8bitdo"
install -d -o "$REAL_USER" -g "$REAL_USER" "$CFG_DIR"
# не затирать существующий conf целиком — только если нет switch_command
if [[ ! -f "$CFG_DIR/gamemode.conf" ]]; then
  install -m 0644 -o "$REAL_USER" -g "$REAL_USER" \
    "$ROOT/config/8bitdo-gamemode.conf" "$CFG_DIR/gamemode.conf"
  echo "Installed $CFG_DIR/gamemode.conf"
else
  if ! grep -q '^switch_command=' "$CFG_DIR/gamemode.conf" 2>/dev/null; then
    echo "switch_command=/usr/local/bin/8bitdo-switch-gamemode" >>"$CFG_DIR/gamemode.conf"
  fi
  echo "Kept existing $CFG_DIR/gamemode.conf"
fi

if ! command -v steamosctl >/dev/null 2>&1; then
  echo "WARN: steamosctl не найден (нужен steamos-manager на deck-образе)."
else
  echo "OK: steamosctl present"
fi

echo ""
echo "Готово. Рекомендуется reboot (InputPlumber)."
echo "Затем: systemctl --user restart 8bitdo-gamemode-hotkey.service"
echo "Заметки: docs/bazzite44.md"
