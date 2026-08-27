# Bazzite 44 (Deck / HTPC)

Крупная замена стека: **SteamOS-Manager**, **InputPlumber**, Gamescope OGUI, ядро **7.2**.

## Установка слоя 44

```bash
sudo ./scripts/install-bazzite44.sh
# или вместе со всем:
sudo ./scripts/install-all.sh
```

Ставит:

1. InputPlumber ignore: `/etc/inputplumber/devices.d/19-custom-2dc8_{6012,310b}.yaml`  
2. `/usr/local/bin/8bitdo-switch-gamemode` (`steamosctl` / return-to-gamemode)  
3. при отсутствии — `~/.config/8bitdo/gamemode.conf`

Снятие: `sudo ./scripts/uninstall-bazzite44.sh`

## Типичные симптомы после апдейта

### Геймпад «сам заработал»
Wake / D-Input / хоткеи часто ок без installer. Слой 44 нужен при **дублях** InputPlumber.

### Автовход: Plasma сначала
```bash
steamosctl set-default-login-mode desktop
steamosctl set-default-desktop-session plasma.desktop
# если всё равно Game Mode:
sudo ./scripts/fix-desktop-autologin.sh
sudo systemctl reboot
```

### Ярлыки без sudo
Старые `.desktop` с `pkexec` на 44 мёртвые:
```bash
./scripts/install-gamemode-desktop-shortcuts.sh
```

### Desktop OLED выбелен
Game Mode → Developer → **Принудительная компоновка**. Запасной путь: HDR off в Game Mode перед выходом на Desktop.

### Дубли вводов
```bash
sudo systemctl disable --now inputplumber.service
```
или Bazzite Portal → Troubleshooting → InputPlumber.

## Откат

```bash
sudo ostree admin pin 0   # до апдейта
```

Анонс Deck 44: [discourse](https://universal-blue.discourse.group/t/bazzites-biggest-update-deck-44-has-launched-happy-birthday-to-universal-blue/12373).
