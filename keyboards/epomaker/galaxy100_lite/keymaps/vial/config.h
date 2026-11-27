/* Copyright 2025 Carlos Eduardo de Paula <carlosedp@gmail.com>
 * Copyright 2025 EPOMAKER <https://github.com/Epomaker>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

#pragma once

// Unique 8-byte Vial keyboard UID
#define VIAL_KEYBOARD_UID {0x86, 0x19, 0x2D, 0xA4, 0xCD, 0xC6, 0x5D, 0xAB}

// Security unlock combo: Esc (0, 0) + Enter (3, 13)
#define VIAL_UNLOCK_COMBO_ROWS { 0, 3 }
#define VIAL_UNLOCK_COMBO_COLS { 0, 13 }

// EEPROM & 16 KB RAM budget tuning within shared EEPROM_SIZE = 2048 (MAX_ADDR = 1983):
//     EECONFIG + VIA header        :   46 B
//     5 layers * (7 * 16 * 2 + 4)  : 1140 B -> ends at 1186
//     QMK Settings                 :   40 B -> ends at 1226
//     16 Tap Dance (16 * 10)       :  160 B -> ends at 1386
//     16 Combos (16 * 10)          :  160 B -> ends at 1546
//     16 Key Overrides (16 * 10)   :  160 B -> ends at 1706
//     8 Alt Repeat Keys (8 * 6)    :   48 B -> ends at 1754
//     Dynamic macros (up to 1983)  :  230 B
#undef DYNAMIC_KEYMAP_LAYER_COUNT
#define DYNAMIC_KEYMAP_LAYER_COUNT 5

#define VIAL_TAP_DANCE_ENTRIES 16
#define VIAL_COMBO_ENTRIES 16
#define VIAL_KEY_OVERRIDE_ENTRIES 16
#define VIAL_ALT_REPEAT_KEY_ENTRIES 8

// Default to a VialRGB-mapped effect so Vial's Lighting tab syncs cleanly on connect
#undef RGB_MATRIX_DEFAULT_MODE
#define RGB_MATRIX_DEFAULT_MODE RGB_MATRIX_CYCLE_LEFT_RIGHT

// Save 303 B of RAM on the 16 KB ES32 FS026 (SignalRGB already provides direct per-key streaming)
#define VIALRGB_NO_DIRECT

// Disable RGB Matrix effects not supported by VialRGB to stay well within ES32 FS026
// bootloader Flash and 16 KB RAM limits (PIXEL_FLOW alone consumes 303 B static RAM)
#undef ENABLE_RGB_MATRIX_PIXEL_FLOW
#undef ENABLE_RGB_MATRIX_FLOWER_BLOOMING
#undef ENABLE_RGB_MATRIX_STARLIGHT
#undef ENABLE_RGB_MATRIX_STARLIGHT_SMOOTH
#undef ENABLE_RGB_MATRIX_STARLIGHT_DUAL_HUE
#undef ENABLE_RGB_MATRIX_STARLIGHT_DUAL_SAT
#undef ENABLE_RGB_MATRIX_RIVERFLOW

