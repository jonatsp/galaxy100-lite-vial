#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VIAL_DIR="${ROOT_DIR}/vial-qmk"
CHIBIOS_CONTRIB_DIR="${VIAL_DIR}/lib/chibios-contrib"
VIAL_PATCH_FILE="${ROOT_DIR}/patches/digital_rain_random8.patch"
CHIBIOS_PATCH_FILE="${ROOT_DIR}/patches/chibios_es32_rcu_no_double.patch"
DIST_DIR="${ROOT_DIR}/dist"

KEYBOARD="epomaker/galaxy100_lite"
KEYMAP="vial"
BIN_NAME="epomaker_galaxy100_lite_vial.bin"
ELF_NAME=".build/epomaker_galaxy100_lite_vial.elf"

# Commit on qmk/ChibiOS-Contrib containing Epomaker's ES32 FS026 USB LLD
# enumeration fix and system_fs026.h header guard fix.
CHIBIOS_CONTRIB_COMMIT="16782528eda8d7471b768ce0f4b4458807b00328"

# Only initialize the 4 nested submodules required to build ES32 FS026
# (avoids pulling unused pico-sdk / lvgl / googletest / vusb).
NESTED_SUBMODULES=(
    "lib/chibios"
    "lib/chibios-contrib"
    "lib/lufa"
    "lib/printf"
)

apply_patch_to() {
    local repo_dir="$1"
    local patch_file="$2"
    if git -C "${repo_dir}" apply --reverse --check "${patch_file}" 2>/dev/null; then
        echo "==> Patch already applied: $(basename "${patch_file}")"
    else
        echo "==> Applying patch: $(basename "${patch_file}")"
        git -C "${repo_dir}" apply "${patch_file}"
    fi
}

revert_patch_in() {
    local repo_dir="$1"
    local patch_file="$2"
    if [[ -d "${repo_dir}/.git" || -f "${repo_dir}/.git" ]]; then
        if git -C "${repo_dir}" apply --reverse --check "${patch_file}" 2>/dev/null; then
            git -C "${repo_dir}" apply --reverse "${patch_file}"
        fi
    fi
}

setup() {
    echo "==> Initializing vial-qmk submodule..."
    git -C "${ROOT_DIR}" submodule update --init --depth 1 vial-qmk \
        || git -C "${ROOT_DIR}" submodule update --init vial-qmk

    # Revert chibios-contrib patch temporarily if re-running setup on a patched tree
    revert_patch_in "${CHIBIOS_CONTRIB_DIR}" "${CHIBIOS_PATCH_FILE}"

    echo "==> Initializing required nested ChibiOS/QMK submodules..."
    git -C "${VIAL_DIR}" submodule update --init --depth 1 "${NESTED_SUBMODULES[@]}" \
        || git -C "${VIAL_DIR}" submodule update --init "${NESTED_SUBMODULES[@]}"

    echo "==> Pinning lib/chibios-contrib to ES32 FS026 fix (${CHIBIOS_CONTRIB_COMMIT:0:10})..."
    local current_sha
    current_sha="$(git -C "${CHIBIOS_CONTRIB_DIR}" rev-parse HEAD 2>/dev/null || true)"
    if [[ "${current_sha}" != "${CHIBIOS_CONTRIB_COMMIT}" ]]; then
        git -C "${CHIBIOS_CONTRIB_DIR}" fetch --depth 1 origin "${CHIBIOS_CONTRIB_COMMIT}"
        git -C "${CHIBIOS_CONTRIB_DIR}" checkout --detach "${CHIBIOS_CONTRIB_COMMIT}"
    fi
    echo "==> Setup complete."
}

apply_patches() {
    apply_patch_to "${VIAL_DIR}" "${VIAL_PATCH_FILE}"
    apply_patch_to "${CHIBIOS_CONTRIB_DIR}" "${CHIBIOS_PATCH_FILE}"
}

sync_dir() {
    local src="$1"
    local dst="$2"
    mkdir -p "${dst}"
    # Copy only new or modified files so untouched files keep their mtimes for incremental builds
    (cd "${src}" && find . -type f) | while IFS= read -r rel; do
        if [[ ! -f "${dst}/${rel}" ]] || ! cmp -s "${src}/${rel}" "${dst}/${rel}"; then
            mkdir -p "$(dirname "${dst}/${rel}")"
            cp "${src}/${rel}" "${dst}/${rel}"
        fi
    done
    # Remove stale files that no longer exist in source
    (cd "${dst}" && find . -type f) | while IFS= read -r rel; do
        if [[ ! -f "${src}/${rel}" ]]; then
            rm -f "${dst}/${rel}"
        fi
    done
    find "${dst}" -mindepth 1 -type d -empty -delete
}

sync_overlay() {
    echo "==> Syncing Galaxy 100 Lite board and rdmctmzt_common overlay into vial-qmk/..."
    sync_dir "${ROOT_DIR}/keyboards/epomaker/galaxy100_lite" "${VIAL_DIR}/keyboards/epomaker/galaxy100_lite"
    sync_dir "${ROOT_DIR}/lib/rdmctmzt_common" "${VIAL_DIR}/lib/rdmctmzt_common"
}

build() {
    if [[ ! -d "${VIAL_DIR}/lib/chibios/os" || ! -d "${CHIBIOS_CONTRIB_DIR}/os" ]]; then
        setup
    fi

    apply_patches
    sync_overlay

    local jobs
    jobs="$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)"
    echo "==> Building ${KEYBOARD}:${KEYMAP} (jobs=${jobs})..."
    # Invoke build_keyboard.mk directly to avoid scanning 3,000+ keyboards via `qmk list-keyboards`
    make -r -R -C "${VIAL_DIR}" -f builddefs/build_keyboard.mk \
        KEYBOARD="${KEYBOARD}" KEYMAP="${KEYMAP}" QMK_BIN=qmk SILENT=false SKIP_GIT=yes -j"${jobs}"

    mkdir -p "${DIST_DIR}"
    cp -f "${VIAL_DIR}/${BIN_NAME}" "${DIST_DIR}/${BIN_NAME}"

    echo ""
    echo "==> Build succeeded: ${DIST_DIR}/${BIN_NAME}"
    local bin_size
    bin_size="$(wc -c < "${DIST_DIR}/${BIN_NAME}")"
    echo "    Flash size : ${bin_size} bytes"
    if command -v arm-none-eabi-objdump >/dev/null 2>&1 && [[ -f "${VIAL_DIR}/${ELF_NAME}" ]]; then
        local heap_hex
        heap_hex="$(arm-none-eabi-objdump -h "${VIAL_DIR}/${ELF_NAME}" | awk '$2 == ".heap" {print $3}')"
        if [[ -n "${heap_hex}" ]]; then
            local heap_dec=$((16#${heap_hex}))
            local ram_used=$((16384 - heap_dec))
            echo "    RAM usage  : ${ram_used} / 16384 bytes (${heap_dec} bytes free .heap)"
        fi
    fi
    if command -v sha256sum >/dev/null 2>&1; then
        echo "    SHA-256    : $(sha256sum "${DIST_DIR}/${BIN_NAME}" | awk '{print $1}')"
    fi
}

clean() {
    echo "==> Cleaning build outputs..."
    rm -rf "${DIST_DIR}" "${VIAL_DIR}/.build" \
        "${VIAL_DIR}/epomaker_galaxy100_lite_vial.bin" \
        "${VIAL_DIR}/epomaker_galaxy100_lite_vial.hex" \
        "${VIAL_DIR}/epomaker_galaxy100_lite_vial.elf"
}

reset() {
    echo "==> Resetting vial-qmk/ overlay and patches..."
    revert_patch_in "${CHIBIOS_CONTRIB_DIR}" "${CHIBIOS_PATCH_FILE}"
    revert_patch_in "${VIAL_DIR}" "${VIAL_PATCH_FILE}"
    rm -rf "${VIAL_DIR}/keyboards/epomaker/galaxy100_lite" "${VIAL_DIR}/lib/rdmctmzt_common"
    clean
}

case "${1:-build}" in
    setup) setup ;;
    build) build ;;
    clean) clean ;;
    reset) reset ;;
    *)
        echo "Usage: $0 {setup|build|clean|reset}" >&2
        exit 1
        ;;
esac
