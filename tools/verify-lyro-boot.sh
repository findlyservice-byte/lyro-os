#!/usr/bin/env bash
# Verify that a booted LYRO Android emulator has completed startup and
# selected the LYRO native HOME activity.
#
# Usage:
#   adb start-server
#   bash tools/verify-lyro-boot.sh

set -Eeuo pipefail

ADB_BIN="$(command -v adb || true)"
if [[ -z "${ADB_BIN}" ]]; then
    echo "ERROR: adb is not in PATH."
    exit 2
fi

DEVICE_ARGS=()
if [[ -n "${ANDROID_SERIAL:-}" ]]; then
    DEVICE_ARGS=(-s "${ANDROID_SERIAL}")
fi

echo "Waiting for Android device..."
"${ADB_BIN}" "${DEVICE_ARGS[@]}" wait-for-device

echo "Waiting for Android boot to complete..."
BOOTED=""
for attempt in $(seq 1 180); do
    BOOTED="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"
    if [[ "${BOOTED}" == "1" ]]; then
        break
    fi
    sleep 2
done

if [[ "${BOOTED}" != "1" ]]; then
    echo "ERROR: Android did not report sys.boot_completed=1."
    exit 3
fi

VERSION="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell getprop ro.lyro.version | tr -d '\r')"
MODEL="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell getprop ro.product.model | tr -d '\r')"
PACKAGE_PATH="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell pm path com.lyro.home 2>/dev/null | tr -d '\r')"
HOME_RESOLUTION="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME 2>/dev/null | tr -d '\r' | tail -n 1)"

echo "Android boot: complete"
echo "LYRO version: ${VERSION:-missing}"
echo "Device model: ${MODEL:-unknown}"
echo "Launcher package: ${PACKAGE_PATH:-missing}"
echo "Resolved HOME: ${HOME_RESOLUTION:-missing}"

if [[ "${VERSION}" != "0.1.0" ]]; then
    echo "ERROR: LYRO system property was not found or has the wrong version."
    exit 4
fi

if [[ -z "${PACKAGE_PATH}" ]]; then
    echo "ERROR: LyroHome is not installed on this image."
    exit 5
fi

if [[ "${HOME_RESOLUTION}" != *"com.lyro.home"* ]]; then
    echo "ERROR: Android is not resolving the HOME action to LyroHome."
    exit 6
fi

"${ADB_BIN}" "${DEVICE_ARGS[@]}" shell am start -a android.intent.action.MAIN -c android.intent.category.HOME >/dev/null
echo "PASS: LYRO booted and Android resolved LYRO Home as the home screen."
