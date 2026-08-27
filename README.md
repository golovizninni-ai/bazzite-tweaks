# bazzite-tweaks

Твики для **Bazzite Deck/HTPC** + **8BitDo Ultimate 2 Wireless** (2.4 ГГц донгл):

- сон / док без ложных пробуждений  
- wake **только** геймпадом (клава/мышь не будят)  
- D-Input в Steam без Restart (USB re-enum)  
- хоткеи и ярлыки → Game Mode (монитор / ТВ)  
- автовход в **Plasma**, Game Mode по запросу  
- слой Bazzite **44** (InputPlumber ignore)

Проверено на HTPC: Desktop-first, Monitor `DP-1`, TV `DP-3`.

---

## Быстрый старт

```bash
git clone https://github.com/golovizninni-ai/bazzite-tweaks.git
cd bazzite-tweaks
sudo ./scripts/install-all.sh
# reboot
```

Снятие: `sudo ./scripts/uninstall-all.sh`  
Опции: `--dry-run`, `--no-44`, `--force-44`  
Детект: `./scripts/8bitdo-detect-bazzite.sh`

### HTPC: Desktop сначала, Game Mode по ярлыку

```bash
sudo ./scripts/fix-desktop-autologin.sh   # SDDM → Plasma
./scripts/install-gamemode-desktop-shortcuts.sh
# reboot
```

| Действие | Как |
|----------|-----|
| Game Mode монитор | Ярлык **GameMode (Monitor)** или **Start+Select+LB+RB** |
| Game Mode ТВ | Ярлык **GameMode (TV)** или **Start+Select+LT+RT** |
| Коннекторы | `~/.config/8bitdo/gamemode.conf` → `monitor_connector` / `tv_connector` |

---

## Что ставит `install-all`

1. **Sleep/dock** — wait idle `6013` перед suspend; post-resume отсекает ложный wake  
2. **Wake only 8BitDo** — USB wake только на пути донгла (не `10-wakeup-usb-hubs`)  
3. **D-Input re-enum** — короткий USB reset при появлении `2dc8:6012`  
4. **hidraw uaccess** — гиро / extended buttons  
5. **Hotkey** — user-служба + evdev `MODE=0666`  
6. **Bazzite 44** — InputPlumber ignore `6012`/`310b` + `8bitdo-switch-gamemode` (`steamosctl`)

На 44 часть wake/D-Input/хоткеев может уже работать «из коробки»; слой 44 всё равно нужен при дублях от InputPlumber.

---

## Режимы геймпада (PID)

| Режим | PID | Как |
|-------|-----|-----|
| Idle (док / Home off) | `6013` | — |
| D-Input | `6012` | **B+Home** при включении |
| XInput | `310b` | **X+Home** |

VID `2dc8`. Для Steam Input (гиро, L4/R4, PL/PR) нужен **D-Input**.

---

## BIOS / ACPI (wake)

- Wake from USB — вкл; ErP/Deep S5 — выкл  
- `cat /proc/acpi/wakeup | grep XHC` → `*enabled`  
- Gigabyte «чёрный экран после сна»: `ujust _toggle-gigabyte-wake-fix`  

Диагностика: `sudo ./scripts/8bitdo-wakeup-check.sh`

---

## Bazzite 44

Подробности: [docs/bazzite44.md](docs/bazzite44.md).

```bash
sudo ./scripts/install-bazzite44.sh
# дубли вводов:
# sudo systemctl disable --now inputplumber.service
```

Перед крупным апдейтом: `sudo ostree admin pin 0`.

---

## HDR / цвета (без скриптов)

- **Desktop OLED выбелен** после Game Mode: Developer → **Принудительная компоновка** (Force Composite) — часто чинит Desktop и не ломает Game Mode.  
- Если Game Mode выбелился: QAM → Display → HDR выкл → вкл.  
- Авто-nudge HDR **не** используем (ломал Decky).

---

## Калибровка стиков 8BitDo

Срыв в ноль на полном вперёд — аппаратная калибровка:

1. Зажать **LB+RB+Select+Start** ~8 с (LED мигает)  
2. Крутить стики по краю 2–3 раза; триггеры до упора 2–3 раза  
3. Снова **LB+RB+Select+Start**  

В тесте Steam лёгкая «квадратность» круга — норма. Zero deadzone: Select+Start 5 с. Прошивка: Ultimate Software V2 (Windows/macOS).

---

## Структура

```
bazzite-tweaks/
├── README.md
├── docs/bazzite44.md
├── config/          # sleep + gamemode.conf
├── desktop/         # GameMode Monitor/TV .desktop
├── inputplumber/    # ignore YAML для 44
├── systemd/
├── udev/
└── scripts/         # install-all, sleep, wake, reenum, hotkey, …
```

---

## Ссылки

- [steam-for-linux#12989](https://github.com/ValveSoftware/steam-for-linux/issues/12989) — D-Input до рестарта  
- [steam-for-linux#12154](https://github.com/ValveSoftware/steam-for-linux/issues/12154) — hidraw / extended  
- [bazzite#5046](https://github.com/ublue-os/bazzite/issues/5046) — InputPlumber + 8BitDo  
- [8BitDo Ultimate 2 FAQ](https://support.8bitdo.com/faq/ultimate-2-wireless-controller.html) — калибровка  
