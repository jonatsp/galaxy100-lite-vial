# EPOMAKER Galaxy100 Lite

A customizable 96% (1800) keyboard with 100 keys and a rotary knob, built around the Eastsoft ES32 FS026 microcontroller (Cortex-M0, 128 KB Flash / 16 KB RAM). It uses the open-source [`lib/rdmctmzt_common`](../../../lib/rdmctmzt_common/README.md) driver instead of the closed-source `rdr_lib` shipped by the vendor.

* Hardware Supported: EPOMAKER Galaxy100 Lite PCB (ES32 FS026)
* Original QMK Port Maintainer: Carlos Eduardo de Paula ([CarlosEDP](https://github.com/carlosedp))
* Upstream Foundations: [QMK](https://github.com/qmk/qmk_firmware), [Vial](https://github.com/vial-kb/vial-qmk), [SRGBmods](https://github.com/SRGBmods/VialQMK), [EPOMAKER](https://github.com/Epomaker), and Finalkey / [LiWenLiu](https://github.com/LiuLiuQMK)
* Firmware Target: `epomaker/galaxy100_lite:vial` (Vial + VialRGB + SignalRGB)

## Building & Flashing

From the repository root:

```bash
make setup
make build
```

1. Switch the keyboard to **USB** mode and hold **Esc** while plugging in the USB cable.
2. Copy `dist/epomaker_galaxy100_lite_vial.bin` onto the mounted USB bootloader drive.
3. The drive unmounts and the keyboard restarts with the new Vial firmware.
4. If 2.4 GHz wireless does not work after flashing, switch to 2.4 GHz mode and rebind by pressing **Fn + R** (hold ~3 seconds until `R` blinks green to re-pair the dongle).

## Vial & SignalRGB Summary

* **Auto-detection**: Open [vial.rocks](https://vial.rocks) or the Vial desktop app over wired USB — no JSON sideloading required.
* **Unlock combo**: Hold **Esc + Enter** when prompted by Vial.
* **EEPROM budget (2048 B shared FS026 emulation)**: 5 dynamic layers (Windows, macOS, Windows Fn, macOS Fn, 1 spare), QMK Settings, 16 Tap Dance slots, 16 Combos, 16 Key Overrides, 8 Alt Repeat Keys, 5-layer encoder map, and **230 bytes** for dynamic macros.
* **Wireless**: All remaps, macros, combos, tap dances, key overrides, and VialRGB lighting persist to flash and work in Wired USB, 2.4 GHz, and Bluetooth modes.

For full Vial GUI setup instructions, see [`docs/vial_guide.md`](../../../docs/vial_guide.md).

## Layout Notes

`LAYOUT_1800_ansi` has 101 switch positions: 100 keys plus the rotary knob press on `(5, 3)`. Matrix slot `(5, 8)` has no physical switch (LED 17 sits beneath the knob and is lit by RGB Matrix effects).

## Bootloader Recovery

* **Bootmagic**: Hold `Esc` (`(0, 0)`) while plugging in over wired USB.
* **Hardware reset**: Briefly press the reset button on the back of the PCB.
