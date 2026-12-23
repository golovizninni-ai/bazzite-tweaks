# Bazzite Deck 44/45 (HTPC)

Стек Deck: **SteamOS-Manager**, **InputPlumber**, Gamescope OGUI.  
Deck 44: ядро **7.2**. Deck 45: Fedora **45**, на stable **45.20261221** — InputPlumber **0.86.1**, Gamescope **3.17.2**.

Имя файла `bazzite44.md` историческое; слой тот же на 44 и 45.

## Установка слоя 44/45

```bash
sudo ./scripts/install-bazzite44.sh
# или вместе со всем:
sudo ./scripts/install-all.sh
```

Ставит:

1. InputPlumber ignore: `/etc/inputplumber/devices.d/19-custom-2dc8_{6012,310b}.yaml`  
   - `6012` (D-Input): ignore **evdev** и **hidraw** — профиль InputPlumber `60-8bit_do_ultimate_2` иначе может забрать hidraw и спрятать родной D-Input (гиро, L4/R4)  
   - `310b` (XInput): ignore **evdev** (generic gamepad)  
2. `/usr/local/bin/8bitdo-switch-gamemode` (сначала `steamosctl switch-to-game-mode`)  
3. при отсутствии — `~/.config/8bitdo/gamemode.conf`

Снятие: `sudo ./scripts/uninstall-bazzite44.sh`

После установки при живой машине: `inputplumber devices list` — Ultimate 2 не должен стать виртуальным `8bitdo-u2`, если цель — Steam Input на родном D-Input.

## Типичные симптомы после апдейта

### Геймпад «сам заработал»
Wake / D-Input / хоткеи часто ок без installer. Слой нужен при **дублях** InputPlumber.

### Автовход: Plasma сначала
```bash
steamosctl set-default-login-mode desktop
steamosctl set-default-desktop-session plasma.desktop
# если всё равно Game Mode:
sudo ./scripts/fix-desktop-autologin.sh
sudo systemctl reboot
```

### Ярлыки без sudo
Старые `.desktop` с `pkexec` на Deck 44/45 мёртвые:
```bash
./scripts/install-gamemode-desktop-shortcuts.sh
```

Ярлыки и хоткей пишут `OUTPUT_CONNECTOR` в `~/.config/environment.d/10-gamescope-session.conf` и **не затирают** другие ключи этого файла.

### Desktop OLED выбелен
Game Mode → Developer → **Принудительная компоновка**. Запасной путь: HDR off в Game Mode перед выходом на Desktop.

Если Game Mode выбелился: QAM → Display → HDR выкл → вкл.

Авто-nudge HDR не используем (ломал Decky).

Необязательно для внешних HTPC-дисплеев (`DP-1` / `DP-3`): `ujust configure-htpc-auto-hdr`, затем reboot. Пишет `gamescope_hdr_content_driven=true` в `~/.config/environment.d/90-gamescope-hdr.conf`. Это не замена Force Composite и не закрывает баг выбеливания Desktop. Пока Auto-HDR включён, QAM HDR может работать иначе.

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
Bazzite 45: [discourse](https://universal-blue.discourse.group/t/bazzite-45-is-here/12702).
