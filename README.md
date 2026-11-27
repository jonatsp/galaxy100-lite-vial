# Epomaker Galaxy 100 Lite — Vial + SignalRGB Firmware

[![Build Firmware](https://github.com/jonatsp/galaxy100-lite-vial/actions/workflows/build.yml/badge.svg)](https://github.com/jonatsp/galaxy100-lite-vial/actions/workflows/build.yml)
[![Latest Release](https://img.shields.io/github/v/release/jonatsp/galaxy100-lite-vial)](https://github.com/jonatsp/galaxy100-lite-vial/releases)
[![License: GPL-2.0-or-later](https://img.shields.io/badge/License-GPL--2.0--or--later-blue.svg)](LICENSE)

Custom **Vial** firmware for the **Epomaker Galaxy100 Lite** (Eastsoft ES32 FS026 Cortex-M0, 128 KB Flash / 16 KB SRAM) featuring **VialRGB**, **SignalRGB**, **5-layer rotary encoder mapping**, and full **tri-mode wireless** (Wired USB, 2.4 GHz dongle, and Bluetooth 1–3).

Built on [`SRGBmods/VialQMK`](https://github.com/SRGBmods/VialQMK) with the Galaxy 100 Lite board files, Vial keymap, and the open-source `rdmctmzt_common` wireless/RGB/EEPROM driver tuned for the ES32 FS026's tight Flash and RAM limits.

## Features

| Feature | Details |
| :--- | :--- |
| **Vial Auto-Detection** | Plug in over wired USB and open [vial.rocks](https://vial.rocks) or the [Vial desktop app](https://get.vial.today) — no JSON sideloading needed |
| **Security Unlock** | Hold **`Esc` + `Enter`** when prompted by Vial |
| **Dynamic Layers** | **5 layers**: Windows (`0`), macOS (`1`), Windows Fn (`2`), macOS Fn (`3`), User spare (`4`) |
| **Vial Extras** | QMK Settings, **16** Tap Dance, **16** Combos, **16** Key Overrides, **8** Alt Repeat Keys, **230 B** dynamic macros |
| **Rotary Encoder** | Per-layer CCW / CW rotation and knob press mapping across all 5 layers |
| **Lighting** | **VialRGB** onboard effects (persisted to flash, works in all modes) + **SignalRGB** (`0x21`–`0x28` Raw HID streaming over USB) |
| **Wireless & Indicators** | Wired USB, 2.4 GHz, Bluetooth 1–3, battery check (`Fn + B`), Win Lock (`Fn + Win`), Caps Lock, and physical mode switch |
| **Firmware Footprint** | **`62,800` B Flash** (~10 KB smaller than factory VIA) and **`1,632` B free `.heap` RAM** (zero runtime `malloc`) |

## Quick Start: Download & Flash

1. Download `epomaker_galaxy100_lite_vial.bin` from the [Releases](https://github.com/jonatsp/galaxy100-lite-vial/releases) page (or build it from source below).
2. Set the keyboard's rear switch to **USB (wired)** mode and unplug the USB cable.
3. Hold **`Esc`** while plugging the USB cable back in — the keyboard mounts as a USB mass-storage drive (recovery bootloader).
4. Copy `epomaker_galaxy100_lite_vial.bin` onto the mounted USB drive. The drive unmounts automatically and the keyboard reboots into the new firmware.
5. **If 2.4 GHz wireless does not work after flashing:** Switch to 2.4 GHz mode and rebind by pressing **`Fn + R`** (hold for ~3 seconds until the `R` key blinks green if re-pairing with the 2.4 GHz dongle).

> [!TIP]
> The ES32 FS026 hardware bootloader lives in protected flash and is never overwritten by drag-and-drop flashing. Holding **`Esc`** while plugging in always brings back the USB bootloader drive for recovery.

### Configuring in Vial & SignalRGB

- **Vial**: Connect over wired USB, close or pause SignalRGB, and open [vial.rocks](https://vial.rocks) or the Vial desktop app. All saved remaps, layers, macros, overrides, and VialRGB settings persist to flash and work in Wired, 2.4 GHz, and Bluetooth modes.
- **SignalRGB**: Close Vial, keep the keyboard in wired USB mode, and open SignalRGB with a Galaxy 100 Lite plugin (VID `0x36B0`, PID `0x3055`, 101 LEDs).

See **[docs/vial_guide.md](docs/vial_guide.md)** for the full walkthrough of layers, wireless custom keycodes, Tap Dance, Combos, Key Overrides, Rotary Knob, VialRGB, and SignalRGB.

## Building from Source

### Prerequisites

- Linux, WSL, or macOS with `git`, `make`, and `bash`
- [QMK CLI](https://docs.qmk.fm/newbs_getting_started) (`qmk`) and the `arm-none-eabi-gcc` toolchain in `PATH`

### Compile

```bash
git clone https://github.com/jonatsp/galaxy100-lite-vial.git
cd galaxy100-lite-vial

# Initialize vial-qmk and the 4 required ChibiOS/QMK submodules
# (pins lib/chibios-contrib to 16782528ed for the ES32 FS026 USB fix)
make setup

# Apply patches, sync the board/driver overlay, and compile
make build
```

The compiled firmware is written to `dist/epomaker_galaxy100_lite_vial.bin` along with its Flash size, RAM headroom, and SHA-256 checksum.

Other `make` targets:
- `make clean` — removes `dist/` and `vial-qmk/.build/`
- `make reset` — removes overlaid files and reverts both submodule patches so `vial-qmk/` is pristine

### CI & Automated Releases

[`.github/workflows/build.yml`](.github/workflows/build.yml) compiles the firmware on every push, pull request, and manual run inside the official QMK container, verifies Flash/RAM limits and Vial metadata, and uploads `epomaker_galaxy100_lite_vial.bin` + `SHA256SUMS.txt` as workflow artifacts. Pushing a version tag (`v*`) automatically publishes a GitHub Release with the verified binary attached.

## ES32 FS026 Memory Optimizations

The ES32 FS026 has 128 KB total Flash (shared with the USB bootloader and 16.5 KB of emulated EEPROM/user storage at `0x1BE00`–`0x1FFFF`) and **16 KB SRAM**. To keep Vial + VialRGB + SignalRGB comfortably below the bootloader Flash cap with ample RAM headroom:

- **LTO (`LTO_ENABLE = yes`)** in `keyboards/epomaker/galaxy100_lite/keymaps/vial/rules.mk`
- **Integer PLL clock math** ([`patches/chibios_es32_rcu_no_double.patch`](patches/chibios_es32_rcu_no_double.patch)) — replaces `double` PLL0 frequency math in `md_rcu.c` with exact `uint64_t` integer math, dropping ~5.6 KB of Cortex-M0 software floating-point helpers
- **Static debounce buffer** ([`keyboards/epomaker/galaxy100_lite/debounce.c`](keyboards/epomaker/galaxy100_lite/debounce.c)) — identical `asym_eager_defer_pk` algorithm without `malloc()`, preventing newlib's allocator and `__sf`/`_impure_data` stdio tables from being linked (~400 B runtime RAM + ~400 B Flash saved)
- **QMK PRNG in Digital Rain** ([`patches/digital_rain_random8.patch`](patches/digital_rain_random8.patch)) — uses `random8_max()` instead of newlib `rand()` (~2.5 KB Flash saved)
- **RGB Matrix tuning** — enables `VIALRGB_NO_DIRECT` (saves 303 B RAM; SignalRGB provides direct per-key streaming) and disables the 7 RGB Matrix effects not exposed by VialRGB (`PIXEL_FLOW` saves 303 B RAM, plus `FLOWER_BLOOMING`, `STARLIGHT*`, `RIVERFLOW`)
- **Driver & config cleanup** — integer ADC rounding (`user_battery.c`), `CONSOLE_ENABLE`-guarded `printf` (`user_system.c`), `const` LED lookup tables (`user_led_custom.c/.h`), and removal of legacy locking-switch macros

## Repository Layout

```text
├── .github/workflows/build.yml        # GitHub Actions CI build, binary audit & tagged releases
├── Makefile                           # Targets: setup / build / clean / reset
├── scripts/build.sh                   # Submodule setup, incremental overlay sync, patches & build
├── docs/vial_guide.md                 # Vial GUI & SignalRGB configuration guide
├── patches/                           # Upstream patches (digital_rain random8 + ES32 integer PLL)
├── keyboards/epomaker/galaxy100_lite/ # Board definition, static debounce & Vial keymap
├── lib/rdmctmzt_common/               # Open-source ES32 FS026 wireless/RGB/EEPROM/battery driver
└── vial-qmk/                          # Git submodule -> SRGBmods/VialQMK (vial branch)
```

## Credits

This project builds on the work of the open-source keyboard community:

- **[QMK Firmware](https://github.com/qmk/qmk_firmware)** — core keyboard firmware framework
- **[Vial (`vial-kb/vial-qmk`)](https://github.com/vial-kb/vial-qmk)** — real-time keymap, macro, Tap Dance, Combo, Key Override, and VialRGB protocol & configurator
- **[SRGBmods](https://github.com/SRGBmods)** ([`VialQMK`](https://github.com/SRGBmods/VialQMK) & [`EpomakerQMK`](https://github.com/SRGBmods/EpomakerQMK)) — SignalRGB QMK protocol integration and Galaxy 100 Lite source tree
- **Carlos Eduardo de Paula ([`carlosedp/qmk_firmware`](https://github.com/carlosedp/qmk_firmware))** — Epomaker Galaxy 100 Lite QMK port and `rdmctmzt_common` maintenance
- **Finalkey & [LiWenLiu](https://github.com/LiuLiuQMK)** — original open-source `rdmctmzt_common` ES32 FS026 driver
- **[EPOMAKER](https://github.com/Epomaker)** — Galaxy 100 Lite hardware, original board definition, and ES32 FS026 USB LLD fixes
- **[ChibiOS](https://www.chibios.org/)** & **[qmk/ChibiOS-Contrib](https://github.com/qmk/ChibiOS-Contrib)** (including Yaotian Feng and Shanghai Eastsoft Microelectronics) — RTOS and ES32 FS026 HAL/CMSIS support

## License

- Source files in this repository are licensed under **GPL-2.0-or-later** (see [LICENSE](LICENSE)). All original upstream copyright notices are preserved intact, and no proprietary vendor binary blobs (`rdr_lib`) are included.
- Compiled firmware binaries link against ChibiOS (**GPL-3.0**) and the ES32 HAL (**Apache-2.0**), so distributed `.bin` artifacts are subject to **GPL-3.0**. Corresponding source for every release is provided in this repository and its pinned submodule commits.
