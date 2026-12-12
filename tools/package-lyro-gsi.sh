#!/usr/bin/env bash
# Package the generic ARM64 LYRO system image for compatible Treble devices.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/aosp-gsi-source.env"

[[ -n "${AOSP_ROOT:-}" && -f "${AOSP_ROOT}/build/envsetup.sh" ]] || {
    echo "ERROR: Set AOSP_ROOT to the built AOSP checkout."; exit 2;
}
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"
OUTPUT_DIR="${1:-${REPO_ROOT}/dist}"
mkdir -p "${OUTPUT_DIR}"
OUTPUT_DIR="$(cd -- "${OUTPUT_DIR}" && pwd)"
command -v zip >/dev/null 2>&1 || { echo "ERROR: zip is required."; exit 2; }
command -v sha256sum >/dev/null 2>&1 || { echo "ERROR: sha256sum is required."; exit 2; }
command -v repo >/dev/null 2>&1 || { echo "ERROR: repo is required for the source manifest lock."; exit 2; }

cd "${AOSP_ROOT}"
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "${LYRO_AOSP_PRODUCT}-${LYRO_AOSP_VARIANT}"
PRODUCT="$(get_build_var TARGET_PRODUCT)"
DEVICE="$(get_build_var TARGET_DEVICE)"
VARIANT="$(get_build_var TARGET_BUILD_VARIANT)"
PRODUCT_OUT="$(get_build_var PRODUCT_OUT)"

[[ "${PRODUCT}" == "${LYRO_AOSP_PRODUCT}" && "${DEVICE}" == "${LYRO_AOSP_DEVICE}" &&
   "${VARIANT}" == "${LYRO_AOSP_VARIANT}" ]] || {
    echo "ERROR: The selected target is not the configured LYRO ARM64 GSI."; exit 3;
}
[[ -s "${PRODUCT_OUT}/system.img" ]] || {
    echo "ERROR: GSI system.img not found at ${PRODUCT_OUT}/system.img"; exit 3;
}

BUILD_ID="$(get_build_var BUILD_ID)"
PLATFORM_VERSION="$(get_build_var PLATFORM_VERSION)"
ARCHIVE_NAME="LYRO-OS-Android-17-QPR2-GSI-ARM64-userdebug.zip"
ARCHIVE="${OUTPUT_DIR}/${ARCHIVE_NAME}"
[[ ! -e "${ARCHIVE}" ]] || { echo "ERROR: Output already exists: ${ARCHIVE}"; exit 4; }
STAGE="$(mktemp -d "${OUTPUT_DIR}/.lyro-gsi-stage.XXXXXX")"
trap 'rm -rf "${STAGE}"' EXIT
mkdir -p "${STAGE}/images"

# A GSI replaces the generic Android system partition(s), not the phone's
# device-specific bootloader, kernel or vendor implementation.
cp -a "${PRODUCT_OUT}/system.img" "${STAGE}/images/"
for image in system_ext.img product.img; do
    if [[ -s "${PRODUCT_OUT}/${image}" ]]; then
        cp -a "${PRODUCT_OUT}/${image}" "${STAGE}/images/"
    fi
done

repo manifest -r > "${STAGE}/manifest-lock.xml"

cat > "${STAGE}/LYRO-BUILD-INFO.txt" <<INFO
LYRO OS — Android 17 QPR2 ARM64 Generic System Image
AOSP manifest branch: ${AOSP_MANIFEST_BRANCH}
AOSP product:         ${PRODUCT}
AOSP device:          ${DEVICE}
AOSP variant:         ${VARIANT}
Platform version:     ${PLATFORM_VERSION}
AOSP build ID:        ${BUILD_ID}
LYRO version:         0.1.0
Image type:           ARM64 Generic System Image (GSI), userdebug
Device scope:         Treble-compliant ARM64 devices only, subject to per-device validation
Device firmware:      The device's existing boot, kernel and vendor components are not included
Production status:    Development/test build; not production-signed or CTS-certified
INFO

cat > "${STAGE}/README-MOBILE-GSI.txt" <<'README'
LYRO OS — ARM64 Generic System Image (GSI)
=========================================

This archive contains LYRO's generic Android system image for compatible
64-bit ARM Android phones.

What is included
----------------
- The LYRO Android system partition image (system.img).
- system_ext.img and product.img only when the AOSP build generated them.
- The exact resolved AOSP source manifest and build information.
- SHA-256 checksums for the packaged files.

What is not included
--------------------
This is not a complete device firmware bundle. It does not replace or contain
a phone's bootloader, device-specific kernel, vendor partition, modem firmware,
radio firmware or recovery image. Those remain device-specific.

Compatibility requirements
--------------------------
The phone must be ARM64, fully Project Treble-compliant, originally launched
with Android 9 / API 28 or newer, and have an unlockable and already-unlocked
bootloader. VNDK level, partition layout, AVB and the manufacturer's procedure
must also be checked for the exact model and variant before any installation.

Do not attempt to install this image on an unverified device. A mismatched GSI
can prevent the phone from booting, and installation can erase user data or
affect warranty. Keep the manufacturer's original firmware and a recovery
method available. This development image is not CTS-certified or production-
signed and is not recommended as a daily-use system.

No universal flashing script is provided. Installation differs by device.
The exact model and regional variant must be validated before an install guide
or device-specific package can be prepared.
README

(
  cd "${STAGE}"
  find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
)
(
  cd "${STAGE}"
  zip -qr -1 "${ARCHIVE}" .
)
sha256sum "${ARCHIVE}" > "${ARCHIVE}.sha256"

ARCHIVE_BYTES="$(stat -c '%s' "${ARCHIVE}")"
MAX_RELEASE_ASSET_BYTES=$((1900 * 1024 * 1024))
if [[ "${ARCHIVE_BYTES}" -ge "${MAX_RELEASE_ASSET_BYTES}" ]]; then
    split -b 1800M -d -a 3 "${ARCHIVE}" "${ARCHIVE}.part-"
    rm "${ARCHIVE}"
    (
      cd "${OUTPUT_DIR}"
      sha256sum "${ARCHIVE_NAME}".part-* > "${ARCHIVE_NAME}".parts.sha256
    )
fi

echo "LYRO mobile GSI package generated:"
find "${OUTPUT_DIR}" -maxdepth 1 -type f -name 'LYRO-OS-Android-17-QPR2-GSI-ARM64-userdebug*' -printf '  %f (%s bytes)\n' | sort
