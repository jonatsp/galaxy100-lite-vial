# Epomaker Galaxy 100 Lite — Vial GUI Configuration Guide

This guide explains how to connect, unlock, and configure your **Epomaker Galaxy 100 Lite** in the **Vial** configurator after flashing `epomaker_galaxy100_lite_vial.bin`.

---

## 1. Connecting to Vial

1. **Switch to Wired USB mode** (physical mode switch in USB position, or press `Fn + T`) and connect the keyboard with a USB-C data cable.
   - Vial communicates over USB Raw HID, so configuration only works while wired. Once saved, all remaps, layers, macros, combos, tap dances, encoder bindings, QMK settings, and lighting persist in onboard flash and work in **Wired USB, 2.4 GHz, and Bluetooth 1–3** modes.
2. **Close or pause SignalRGB** (and any VIA browser tabs) before opening Vial — only one app should hold the keyboard's Raw HID interface at a time.
3. Open Vial using either:
   - **Web app:** [https://vial.rocks](https://vial.rocks) in a WebHID-compatible browser (Chrome, Edge, Brave, Opera)
   - **Desktop app:** Download from [https://get.vial.today](https://get.vial.today)
4. Click **Start Vial** (web) and select **Epomaker Galaxy100 Lite** from the browser USB prompt.
   - **No JSON sideloading is needed** — the layout definition (`vial.json`) is stored inside the firmware itself.

---

## 2. Unlocking Security (`Esc + Enter`)

For safety, Vial locks sensitive actions (editing Macros, Matrix Tester, Bootloader/Reset keycodes, and QMK Settings) until you confirm physical access:

1. In Vial, click **Security -> Unlock** (or click any locked action to trigger the prompt).
2. Press and hold **`Esc`** (top-left) and **`Enter`** (main Enter key, not Numpad Enter) simultaneously for ~2–3 seconds until the progress bar completes.
3. The keyboard stays unlocked until you click **Security -> Lock**, unplug the cable, or reboot.

---

## 3. Understanding the 5 Layers

Your firmware provides **5 dynamic layers** (`0` through `4`), selectable at the top-left of the **Keymap** tab:

| Layer | Purpose | How it activates by default |
| :---: | :--- | :--- |
| **0** | **Windows Base** | Default startup layer (`Fn` holds `MO(2)`) |
| **1** | **macOS Base** | Toggled via `MW_CH` (`Fn + Left Ctrl`) or `TO(1)` (`Fn` holds `MO(3)`) |
| **2** | **Windows Fn** | Held via `MO(2)` (next to Right Alt on Layer 0) |
| **3** | **macOS Fn** | Held via `MO(3)` (next to Right GUI on Layer 1) |
| **4** | **User Spare** | Blank (`▽` / `KC_TRNS`) — assign `MO(4)`, `TG(4)`, or `LT(4, kc)` on any key to use it |

> **Tip:** `▽` (`KC_TRNS`, transparent) falls through to the active lower layer underneath. Avoid removing your only `MO(2)` / `MO(3)` key unless you assign another way to reach your wireless and `EE_CLR` bindings.

---

## 4. Remapping Keys & Wireless Custom Keycodes

1. In the **Keymap** tab, select a layer (`0`–`4`).
2. Click any key on the top keyboard diagram.
3. Click the desired replacement key in the bottom panel (`Basic`, `ISO/JIS`, `Layers`, `Quantum`, `Backlight`, `App, Media and Mouse`, `User`, `Macro`, `Tap Dance`). Changes apply **immediately** and are written to onboard flash EEPROM automatically.

### Epomaker Wireless & System Keycodes (`User` Tab)

All 16 hardware-specific Galaxy 100 Lite keycodes live under the **`User`** tab in Vial:

| Short Name | Action | Default Location (Layer 2 / 3) |
| :--- | :--- | :--- |
| `MD_BLE1` | Switch to Bluetooth channel 1 | `Fn + Q` |
| `MD_BLE2` | Switch to Bluetooth channel 2 | `Fn + W` |
| `MD_BLE3` | Switch to Bluetooth channel 3 | `Fn + E` |
| `MD_24G` | Switch to 2.4 GHz dongle mode | `Fn + R` |
| `MD_USB` | Switch to Wired USB mode | `Fn + T` |
| `P_BLE1` / `P_BLE2` / `P_BLE3` | Start Bluetooth pairing on channel 1 / 2 / 3 | Unassigned (can hold `MD_BLE1..3` or bind directly) |
| `P_24G` | Start 2.4 GHz receiver pairing | Unassigned (can hold `MD_24G` or bind directly) |
| `QK_BAT` | Display battery percentage across number row (`1`–`=`) | `Fn + B` |
| `QK_WLO` | Toggle Windows key lock | `Fn + Left Win` |
| `SIX_N` | Toggle between 6KRO and NKRO | `Fn + N` |
| `MW_CH` | Toggle between Windows (Layer 0) and macOS (Layer 1) | `Fn + Left Ctrl` |
| `RGB_RTOG` | Toggle all LED zones together | Unassigned |
| `TEST_CL` | Cycle factory LED color test mode | Unassigned |
| `DBG_SW` | Print physical mode switch debug state | Unassigned |

---

## 5. Configuring the Rotary Knob

At the top-right end of Row 0 in Vial's layout diagram, the knob has **three separate bindings per layer**:

1. **Knob Press** (the key right next to `PrtSc`): Defaults to `Mute` (`KC_MUTE`).
2. **Rotate Counter-Clockwise** (first circular encoder tile to the right of the knob): Defaults to `Vol -` on Layers 0–1, `RGBM Bright -` (`RM_VALD`) on Layers 2–3, and `▽` (`KC_TRNS`) on Layer 4.
3. **Rotate Clockwise** (second circular encoder tile): Defaults to `Vol +` on Layers 0–1, `RGBM Bright +` (`RM_VALU`) on Layers 2–3, and `▽` (`KC_TRNS`) on Layer 4.

Click either circular encoder tile and assign any keycode, modifier combo (e.g., `Ctrl + Z` / `Ctrl + Y`, `Ctrl + PgUp` / `Ctrl + PgDn`, `Mouse Wheel Up` / `Down`), or macro — independently for each of the 5 layers.

---

## 6. Using Vial's Advanced Features

Within the ES32 FS026's shared 2,048-byte EEPROM budget, your firmware is configured with the following dynamic limits:

| Feature Tab | Available Capacity | What You Can Build |
| :--- | :--- | :--- |
| **Macros** | **230 bytes** total buffer | Multi-step text strings, shortcut sequences, and delays (`M0`, `M1`, ...). Remember to click **Save** in the Macros tab after editing! |
| **Tap Dance** | **16 slots** (`TD(0)`–`TD(15)`) | Up to 4 actions on a single key: *On Tap*, *On Hold*, *On Double Tap*, and *On Tap + Hold*, with a per-slot tapping term (ms). |
| **Combos** | **16 slots** | Trigger any keycode/macro by pressing 2–4 keys simultaneously (e.g., `J + K` -> `Esc`). |
| **Key Overrides** | **16 slots** | Change what a modified key outputs (e.g., `Shift + Backspace` -> `Delete`). |
| **Alt Repeat Key** | **8 slots** | Customize alternate pairs for QMK's Repeat / Alt Repeat keys (`QK_REP` / `QK_AREP`). |
| **QMK Settings** | Full dynamic settings | Live-tune *Tapping Term*, *Permissive Hold*, *Hold on Other Key Press*, *Chordal Hold*, *Flow Tap Term*, *Combo Term*, *Auto Shift*, *One-Shot Keys*, *Mouse Keys*, and *Grave Escape* without reflashing. |

### Quick Example: Adding a Tap Dance
1. Open the **Tap Dance** tab and pick slot `TD(0)`.
2. Set **On tap** to `Caps Lock`, **On hold** to `MO(4)` (or `Left Ctrl`), and **Tapping term** to `200` ms.
3. Click **Save**.
4. Go back to **Keymap -> Layer 0**, click `Caps Lock`, open the **Tap Dance** bottom tab, and select `TD(0)`.

---

## 7. RGB Lighting (VialRGB) & SignalRGB

### Configuring Lighting in Vial
1. Open the **Lighting** tab in Vial.
2. Adjust **Effect**, **Brightness** (capped at `180` in firmware to stay within power/battery limits), **Speed**, and **Color** live.
3. Click **Save** (or wait for auto-flush) so your lighting preference persists across reboots and wireless modes.
4. On-keyboard RGB shortcuts on Layer 2 / 3 (`RM_TOGG`, `RM_NEXT`, `RM_VALU/D`, `RM_HUEU/D`, `RM_SATU/D`, `RM_SPDU/D`) continue to work at any time.

### Switching to SignalRGB
1. **Close Vial** (both the desktop app and any `vial.rocks` browser tab).
2. Keep the keyboard in **Wired USB mode** and open **SignalRGB** (with a Galaxy 100 Lite `.js` plugin configured for VID `0x36B0`, PID `0x3055`, 101 LEDs).
3. SignalRGB automatically sends the enable command (`0x25`) to enter live per-key streaming mode; hardware indicators (Caps Lock, Win Lock, battery level) continue to overlay cleanly on top.
4. When you close SignalRGB (or unplug into wireless mode), the firmware restores your saved VialRGB effect from EEPROM.

---

## 8. Backing Up, Restoring & Factory Reset

- **Backup your layout:** In Vial, go to **File -> Save current layout...** to save a `.vil` backup file containing all 5 layers, encoder maps, macros, tap dances, combos, key overrides, alt repeat keys, and QMK settings.
- **Restore a backup:** Go to **File -> Load saved layout...** and select your `.vil` file (unlock with `Esc + Enter` first if prompted).
- **Clear EEPROM / reset to firmware defaults:** Hold **`Fn + Backspace`** (`EE_CLR`) for 3 seconds until the keyboard blinks and reboots with the default keymap and settings.

