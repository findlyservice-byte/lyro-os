#!/usr/bin/env bash
# Package the device-specific LYRO ROM output with a source lock and checksums.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/build/grand-prime.env"

LYRO_SAMSUNG_MODEL="${LYRO_SAMSUNG_MODEL:-}" \
    bash "${REPO_ROOT}/tools/check-grand-prime-device.sh"

[[ -n "${AOSP_ROOT:-}" && -f "${AOSP_ROOT}/build/envsetup.sh" ]] || {
    echo "ERROR: AOSP_ROOT must point to the completed LineageOS 14.1 checkout."
    exit 2
}
AOSP_ROOT="$(cd -- "${AOSP_ROOT}" && pwd)"
OUTPUT_DIR="${1:-${REPO_ROOT}/dist}"
mkdir -p "${OUTPUT_DIR}"
OUTPUT_DIR="$(cd -- "${OUTPUT_DIR}" && pwd)"

command -v unzip >/dev/null 2>&1 || { echo "ERROR: unzip is required."; exit 2; }
command -v sha256sum >/dev/null 2>&1 || { echo "ERROR: sha256sum is required."; exit 2; }
command -v repo >/dev/null 2>&1 || { echo "ERROR: repo is required."; exit 2; }

PRODUCT_OUT="${AOSP_ROOT}/out/target/product/${GP_DEVICE}"
[[ -d "${PRODUCT_OUT}" ]] || {
    echo "ERROR: Product output directory is missing: ${PRODUCT_OUT}"
    exit 3
}

mapfile -t ROM_ZIPS < <(find "${PRODUCT_OUT}" -maxdepth 1 -type f -name '*.zip' -name "*${GP_DEVICE}*.zip" -printf '%T@ %p\n' | sort -nr | sed 's/^[^ ]* //')
if [[ "${#ROM_ZIPS[@]}" -ne 1 ]]; then
    echo "ERROR: Expected exactly one device-specific ROM ZIP in ${PRODUCT_OUT}; found ${#ROM_ZIPS[@]}."
    printf '  %s\n' "${ROM_ZIPS[@]}"
    exit 3
fi

SOURCE_ZIP="${ROM_ZIPS[0]}"
unzip -tq "${SOURCE_ZIP}" >/dev/null
DEST="${OUTPUT_DIR}/LYRO-OS-Grand-Prime-${GP_MODEL}-test.zip"
[[ ! -e "${DEST}" ]] || {
    echo "ERROR: Refusing to overwrite existing package: ${DEST}"
    exit 4
}
cp "${SOURCE_ZIP}" "${DEST}"
sha256sum "${DEST}" > "${DEST}.sha256"

cd "${AOSP_ROOT}"
repo manifest -r > "${OUTPUT_DIR}/LYRO-OS-Grand-Prime-${GP_MODEL}-manifest-lock.xml"

cat > "${OUTPUT_DIR}/LYRO-OS-Grand-Prime-${GP_MODEL}-BUILD-INFO.txt" <<INFO
LYRO OS — Samsung Galaxy Grand Prime LTE candidate
Exact model:       ${GP_MODEL}
Device codename:   ${GP_DEVICE}
Source base:       ${GP_PLATFORM_RELEASE}
Product:           ${GP_PRODUCT}
Architecture:      ${GP_ARCH} / ${GP_CPU_ABI}
Build type:        userdebug development test
Physical boot:     NOT YET VALIDATED
Daily use:         NOT RECOMMENDED; legacy Android platform
INFO

echo "LYRO Grand Prime candidate ROM packaged:"
ls -lh "${DEST}" "${DEST}.sha256"
echo "This file is a device-specific test build, not a verified working release."
