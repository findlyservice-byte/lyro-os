#!/usr/bin/env bash
# Package the built LYRO AOSP emulator images for GitHub Releases.
#
# The package is for the generic x86_64 Android emulator only. It is not a
# flashable image for a physical phone.
#
# Usage:
#   AOSP_ROOT=/path/to/aosp tools/package-lyro-image.sh [output-directory]

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/aosp-source.env"

if [[ -z "${AOSP_ROOT:-}" || ! -f "${AOSP_ROOT}/build/envsetup.sh" ]]; then
    echo "ERROR: Set AOSP_ROOT to a complete, built AOSP checkout."
    exit 2
fi
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"
OUTPUT_DIR="${1:-${REPO_ROOT}/dist}"
mkdir -p "${OUTPUT_DIR}"
OUTPUT_DIR="$(cd -- "${OUTPUT_DIR}" && pwd)"

if ! command -v zip >/dev/null 2>&1; then
    echo "ERROR: 'zip' is required to package the LYRO emulator image."
    exit 2
fi
if ! command -v sha256sum >/dev/null 2>&1; then
    echo "ERROR: sha256sum is required to checksum the LYRO image."
    exit 2
fi

cd "${AOSP_ROOT}"
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "${LYRO_AOSP_PRODUCT}-${LYRO_AOSP_VARIANT}"

RESOLVED_PRODUCT="$(get_build_var TARGET_PRODUCT)"
RESOLVED_VARIANT="$(get_build_var TARGET_BUILD_VARIANT)"
RESOLVED_DEVICE="$(get_build_var TARGET_DEVICE)"
PRODUCT_OUT="$(get_build_var PRODUCT_OUT)"
if [[ "${RESOLVED_PRODUCT}" != "${LYRO_AOSP_PRODUCT}" ||
      "${RESOLVED_VARIANT}" != "${LYRO_AOSP_VARIANT}" ||
      "${RESOLVED_DEVICE}" != "${LYRO_AOSP_DEVICE}" ]]; then
    echo "ERROR: Selected AOSP target does not match the pinned LYRO product."
    exit 3
fi

for required in system.img vendor.img userdata.img; do
    if [[ ! -s "${PRODUCT_OUT}/${required}" ]]; then
        echo "ERROR: Missing required emulator image: ${PRODUCT_OUT}/${required}"
        echo "The AOSP build did not produce the expected image set."
        exit 3
    fi
done

BUILD_ID="$(get_build_var BUILD_ID)"
PLATFORM_VERSION="$(get_build_var PLATFORM_VERSION)"
TAG="lyro-android17-qpr2-x86_64-userdebug"
STAGE="$(mktemp -d "${OUTPUT_DIR}/.lyro-stage.XXXXXX")"
trap 'rm -rf "${STAGE}"' EXIT
mkdir -p "${STAGE}/images"

# Keep all partition images and emulator boot files that AOSP produced. This
# intentionally includes optional super, product, system_ext, boot and vbmeta
# images when present, rather than assuming a single-partition layout.
shopt -s nullglob
IMAGE_FILES=(
    "${PRODUCT_OUT}"/*.img
    "${PRODUCT_OUT}"/kernel*
    "${PRODUCT_OUT}"/ramdisk*
    "${PRODUCT_OUT}"/vendor_ramdisk*
)
shopt -u nullglob
if [[ "${#IMAGE_FILES[@]}" -eq 0 ]]; then
    echo "ERROR: No emulator images were found in ${PRODUCT_OUT}."
    exit 3
fi
for file in "${IMAGE_FILES[@]}"; do
    [[ -f "${file}" ]] || continue
    cp -a "${file}" "${STAGE}/images/"
done

repo manifest -r > "${STAGE}/manifest-lock.xml"

cat > "${STAGE}/LYRO-BUILD-INFO.txt" <<INFO
LYRO OS — Android 17 QPR2 emulator development image
AOSP manifest branch: ${AOSP_MANIFEST_BRANCH}
AOSP product:         ${RESOLVED_PRODUCT}
AOSP device:          ${RESOLVED_DEVICE}
AOSP variant:         ${RESOLVED_VARIANT}
Platform version:     ${PLATFORM_VERSION}
AOSP build ID:        ${BUILD_ID}
LYRO version:         0.1.0
Image type:           x86_64 emulator (userdebug)
Security status:      development/test keys; not a production-signed release
Physical device:      not supported by this image
INFO

cat > "${STAGE}/README-RUN-LYRO.txt" <<'README'
LYRO OS — emulator development image
====================================

This archive contains a complete LYRO x86_64 emulator image set built from
the pinned Android 17 QPR2 AOSP source tree.

Requirements
------------
- A 64-bit Linux host.
- The Android Emulator executable available on PATH.
- Hardware virtualization recommended.

Run
---
1. Extract the archive.
2. Open a terminal in the extracted directory.
3. Run: ./run-lyro-emulator.sh

The script uses the images included in the images/ folder and wipes emulator
userdata each time it is launched.

Important
---------
- This is a userdebug emulator build for development and evaluation.
- It is not an installer or flashable image for a physical phone.
- It is not a production-signed image and must not be used as a secure,
  daily-driver mobile operating system.
- The full source revision set used for this build is in manifest-lock.xml.
- Verify the downloaded archive with the adjacent .sha256 file.
README

cat > "${STAGE}/run-lyro-emulator.sh" <<'RUN'
#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_DIR="${ROOT}/images"
EMULATOR_BIN="${EMULATOR:-$(command -v emulator || true)}"
if [[ -z "${EMULATOR_BIN}" || ! -x "${EMULATOR_BIN}" ]]; then
    echo "ERROR: Android Emulator was not found. Put 'emulator' on PATH or set EMULATOR."
    exit 2
fi
for file in system.img vendor.img userdata.img; do
    if [[ ! -s "${IMAGE_DIR}/${file}" ]]; then
        echo "ERROR: Missing ${IMAGE_DIR}/${file}"
        exit 3
    fi
done
exec "${EMULATOR_BIN}" \
    -sysdir "${IMAGE_DIR}" \
    -data "${IMAGE_DIR}/userdata.img" \
    -no-snapshot \
    -wipe-data \
    "$@"
RUN
chmod +x "${STAGE}/run-lyro-emulator.sh"

(
    cd "${STAGE}"
    find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
)

ARCHIVE="${OUTPUT_DIR}/LYRO-OS-Android-17-QPR2-x86_64-userdebug.zip"
if [[ -e "${ARCHIVE}" ]]; then
    echo "ERROR: Output already exists: ${ARCHIVE}"
    echo "Move or remove the previous package before building another."
    exit 4
fi

(
    cd "${STAGE}"
    zip -qr -1 "${ARCHIVE}" .
)
sha256sum "${ARCHIVE}" > "${ARCHIVE}.sha256"

# GitHub Releases limits each individual asset to <2 GiB. Split larger
# archives into 1.8 GiB chunks so every part can be uploaded independently.
ARCHIVE_BYTES="$(stat -c '%s' "${ARCHIVE}")"
MAX_RELEASE_ASSET_BYTES=$((1900 * 1024 * 1024))
if [[ "${ARCHIVE_BYTES}" -ge "${MAX_RELEASE_ASSET_BYTES}" ]]; then
    echo "Package is larger than the safe single-asset limit; splitting it."
    split -b 1800M -d -a 3 "${ARCHIVE}" "${ARCHIVE}.part-"
    rm "${ARCHIVE}"
    (
        cd "${OUTPUT_DIR}"
        sha256sum "$(basename "${ARCHIVE}").part-"* > "$(basename "${ARCHIVE}").parts.sha256"
    )
fi

echo "LYRO emulator image package created:"
find "${OUTPUT_DIR}" -maxdepth 1 -type f -name 'LYRO-OS-Android-17-QPR2-x86_64-userdebug*' -printf '  %f (%s bytes)\n' | sort
