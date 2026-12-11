#!/usr/bin/env bash
# Package the built LYRO x86_64 emulator images into one portable ZIP.
#
# Usage after an AOSP build:
#   AOSP_ROOT=/path/to/aosp bash tools/package-lyro-emulator.sh
#
# Optional:
#   PRODUCT_OUT=/path/to/out/target/product/emulator_x86_64
#   OUTPUT_ARCHIVE=/path/to/lyro-os-emulator.zip
#
# When PRODUCT_OUT is not supplied, the script selects the LYRO lunch target
# from an existing AOSP checkout and resolves PRODUCT_OUT itself.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"

if [[ -z "${PRODUCT_OUT:-}" ]]; then
    if [[ -z "${AOSP_ROOT:-}" ]]; then
        echo "ERROR: Set PRODUCT_OUT or AOSP_ROOT."
        exit 2
    fi

    AOSP_ROOT="$(cd -- "${AOSP_ROOT}" 2>/dev/null && pwd)" || {
        echo "ERROR: AOSP_ROOT does not exist."
        exit 2
    }

    if [[ ! -f "${AOSP_ROOT}/build/envsetup.sh" ]]; then
        echo "ERROR: AOSP_ROOT is not an AOSP source tree."
        exit 2
    fi

    cd "${AOSP_ROOT}"
    # shellcheck disable=SC1091
    source build/envsetup.sh
    lunch lyro_x86_64-userdebug

    ACTUAL_PRODUCT="$(get_build_var TARGET_PRODUCT)"
    if [[ "${ACTUAL_PRODUCT}" != "lyro_x86_64" ]]; then
        echo "ERROR: Expected lyro_x86_64, got ${ACTUAL_PRODUCT}."
        exit 3
    fi

    PRODUCT_OUT="$(get_build_var PRODUCT_OUT)"
fi

PRODUCT_OUT="$(cd -- "${PRODUCT_OUT}" 2>/dev/null && pwd)" || {
    echo "ERROR: PRODUCT_OUT does not exist: ${PRODUCT_OUT}"
    exit 2
}

OUTPUT_ARCHIVE="${OUTPUT_ARCHIVE:-${PRODUCT_OUT}/lyro-os-emulator.zip}"
OUTPUT_ARCHIVE_DIR="$(dirname -- "${OUTPUT_ARCHIVE}")"
mkdir -p "${OUTPUT_ARCHIVE_DIR}"

REQUIRED_IMAGES=(system.img vendor.img userdata.img)
for image in "${REQUIRED_IMAGES[@]}"; do
    if [[ ! -s "${PRODUCT_OUT}/${image}" ]]; then
        echo "ERROR: Required emulator image is missing or empty: ${image}"
        exit 4
    fi
done

KERNEL=""
for candidate in kernel-ranchu-64 kernel-ranchu kernel-qemu; do
    if [[ -s "${PRODUCT_OUT}/${candidate}" ]]; then
        KERNEL="${candidate}"
        break
    fi
done
if [[ -z "${KERNEL}" ]]; then
    echo "ERROR: No emulator kernel found (kernel-ranchu-64, kernel-ranchu or kernel-qemu)."
    exit 4
fi

RAMDISK=""
for candidate in ramdisk.img ramdisk-qemu.img; do
    if [[ -s "${PRODUCT_OUT}/${candidate}" ]]; then
        RAMDISK="${candidate}"
        break
    fi
done
if [[ -z "${RAMDISK}" ]]; then
    echo "ERROR: No emulator ramdisk found (ramdisk.img or ramdisk-qemu.img)."
    exit 4
fi

if ! command -v zip >/dev/null 2>&1; then
    echo "ERROR: The zip utility is required to package emulator images."
    exit 5
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

FILES=()
for candidate in \
    system.img vendor.img userdata.img super.img \
    boot.img vendor_boot.img init_boot.img \
    ramdisk.img ramdisk-qemu.img \
    kernel-ranchu-64 kernel-ranchu kernel-qemu \
    system-qemu.img vendor-qemu.img userdata-qemu.img \
    encryptionkey.img VerifiedBootParams.textproto \
    advancedFeatures.ini config.ini hardware-qemu.ini; do
    if [[ -s "${PRODUCT_OUT}/${candidate}" ]]; then
        cp -- "${PRODUCT_OUT}/${candidate}" "${TMP_DIR}/${candidate}"
        FILES+=("${candidate}")
    fi
done

cat > "${TMP_DIR}/LYRO-EMULATOR-README.txt" <<EOF
LYRO OS — x86_64 emulator image bundle
======================================

Product: LYRO OS (lyro_x86_64-userdebug)
Source output: ${PRODUCT_OUT}
Required images: system.img, vendor.img, userdata.img
Kernel: ${KERNEL}
Ramdisk: ${RAMDISK}

This bundle contains the emulator images produced by an AOSP build.
It does not include the Android Emulator application or host-side emulator
libraries. The bundle is not a phone firmware package and must not be flashed
to a physical device.

For emulator testing, extract the archive and use a compatible AOSP/Android
Emulator installation with the included system, vendor, kernel and ramdisk
images. Keep all extracted image files together.
EOF

rm -f -- "${OUTPUT_ARCHIVE}"
(
    cd "${TMP_DIR}"
    zip -q -9 "${OUTPUT_ARCHIVE}" "${FILES[@]}" LYRO-EMULATOR-README.txt
)

if [[ ! -s "${OUTPUT_ARCHIVE}" ]]; then
    echo "ERROR: Emulator archive was not created."
    exit 6
fi

echo "LYRO emulator bundle created:"
echo "  ${OUTPUT_ARCHIVE}"
echo "Included files:"
printf '  %s\n' "${FILES[@]}" LYRO-EMULATOR-README.txt
