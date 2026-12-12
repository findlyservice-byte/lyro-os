#!/usr/bin/env bash
# Verify Android boot, LYRO's privileged setup permission, first-run flow and HOME.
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
SETUP_WIZARD_MODE="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell getprop ro.setupwizard.mode | tr -d '\r')"
PACKAGE_PATH="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell pm path com.lyro.home 2>/dev/null | tr -d '\r')"
HOME_RESOLUTION="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME 2>/dev/null | tr -d '\r' | tail -n 1)"
PACKAGE_DETAILS="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell dumpsys package com.lyro.home 2>/dev/null | tr -d '\r')"
SECURE_PERMISSION="$(grep -m1 'android.permission.WRITE_SECURE_SETTINGS:' <<<"${PACKAGE_DETAILS}" || true)"
DEVICE_PROVISIONED="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell settings get global device_provisioned | tr -d '\r')"
USER_SETUP_COMPLETE="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell settings get secure user_setup_complete | tr -d '\r')"

echo "Android boot: complete"
echo "LYRO version: ${VERSION:-missing}"
echo "Device model: ${MODEL:-unknown}"
echo "AOSP Setup Wizard mode: ${SETUP_WIZARD_MODE:-missing}"
echo "Launcher package: ${PACKAGE_PATH:-missing}"
echo "Resolved HOME: ${HOME_RESOLUTION:-missing}"
echo "Secure settings permission: ${SECURE_PERMISSION:-missing}"
echo "Device provisioned: ${DEVICE_PROVISIONED:-unknown}"
echo "User setup complete: ${USER_SETUP_COMPLETE:-unknown}"

if [[ "${VERSION}" != "0.1.0" ]]; then
    echo "ERROR: LYRO system property was not found or has the wrong version."
    exit 4
fi

if [[ "${SETUP_WIZARD_MODE}" != "DISABLED" ]]; then
    echo "ERROR: The AOSP Setup Wizard must be disabled so LYRO's first-run setup can take over."
    exit 10
fi

if [[ -z "${PACKAGE_PATH}" ]]; then
    echo "ERROR: LyroHome is not installed on this image."
    exit 5
fi

if [[ "${HOME_RESOLUTION}" != *"com.lyro.home"* ]]; then
    echo "ERROR: Android is not resolving the HOME action to LyroHome."
    exit 6
fi

if [[ "${SECURE_PERMISSION}" != *"granted=true"* ]]; then
    echo "ERROR: LyroHome does not have WRITE_SECURE_SETTINGS granted."
    exit 7
fi

"${ADB_BIN}" "${DEVICE_ARGS[@]}" shell am start -a android.intent.action.MAIN -c android.intent.category.HOME >/dev/null
sleep 2
ACTIVITY_STATE="$("${ADB_BIN}" "${DEVICE_ARGS[@]}" shell dumpsys activity activities | grep -E 'mResumedActivity|topResumedActivity' || true)"

if [[ "${DEVICE_PROVISIONED}" != "1" || "${USER_SETUP_COMPLETE}" != "1" ]]; then
    if ! grep -q 'com.lyro.home/.SetupActivity' <<<"${ACTIVITY_STATE}"; then
        echo "${ACTIVITY_STATE}"
        echo "ERROR: The unprovisioned device did not open LYRO's first-run setup."
        exit 8
    fi
    echo "PASS: LYRO first-run setup is active on the unprovisioned device."
else
    if ! grep -q 'com.lyro.home/.HomeActivity' <<<"${ACTIVITY_STATE}"; then
        echo "${ACTIVITY_STATE}"
        echo "ERROR: Android did not return to LYRO Home after setup."
        exit 9
    fi
    echo "PASS: LYRO booted, is provisioned and resolved LYRO Home as the home screen."
fi
