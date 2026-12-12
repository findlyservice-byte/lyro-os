# Building LYRO OS

This project now has a separate legacy device port for the Samsung Galaxy Grand Prime LTE candidate. The Android 17 GSI and emulator pipelines remain separate and must not be used for this old handset.

## 1. Grand Prime candidate

The only researched candidate currently registered is:

- Exact model: **SM-G530MU**
- Device codename: gprimeltezt
- Base: LineageOS 14.1 / Android 7.1.2
- Architecture: 32-bit ARMv7 / armeabi-v7a
- SoC family: Qualcomm MSM8916 / Snapdragon 410

The commercial name "Galaxy Grand Prime 4G" does not uniquely identify the board variant. Confirm the model number under **Settings → About phone → Model number**. Build scripts refuse every model code except SM-G530MU. Do not use this profile for SM-G530Y, SM-G530M, SM-G530H or other variants.

Upstream device sources:
- [SM-G530MU device tree](https://github.com/Galaxy-MSM8916/android_device_samsung_gprimeltezt)
- [Shared Grand Prime LTE tree](https://github.com/Galaxy-MSM8916/android_device_samsung_gprimelte-common)
- [MSM8916 common tree](https://github.com/Galaxy-MSM8916/android_device_samsung_msm8916-common)
- [MSM8916 kernel](https://github.com/Galaxy-MSM8916/android_kernel_samsung_msm8916)

## 2. Legacy LYRO integration

The Android 7 product does not inherit LYRO's modern Android 17 product makefile. It uses:
- vendor/lyro/products/lyro_gprimeltezt.mk
- vendor/lyro/lyro-grand-prime.mk
- vendor/lyro/apps/LyroHome/Android.mk
- vendor/lyro/apps/LyroHome/AndroidManifest-legacy.xml

The legacy launcher uses a reduced-memory path on devices that Android reports as low-RAM. It avoids loading a large wallpaper drawable as a live launcher background and uses fewer app-grid columns.

## 3. Build prerequisites

Use a dedicated Linux x86_64 build host with:
- JDK 8 (LineageOS 14.1 / Android 7.1 legacy build tooling).
- Git and Google's repo launcher.
- Python and standard build tools required by the legacy LineageOS branch.
- Adequate free disk and memory for a full Android source checkout and compile.

This is not the same host/toolchain as Android 17 QPR2. Do not try to build the legacy branch with JDK 17/21/25 and assume it will work.

## 4. Proprietary vendor files

The device tree and kernel are not enough. Camera, modem/radio, graphics, audio and sensor hardware rely on proprietary vendor files that are specific to the phone model and firmware.

The legacy device makefiles inherit three proprietary layers:

- `vendor/samsung/gprimeltezt/gprimeltezt-vendor.mk`
- `vendor/samsung/gprimelte-common/gprimelte-common-vendor.mk`
- `vendor/samsung/msm8916-common/msm8916-common-vendor.mk`

The corresponding device/common extraction scripts and firmware provenance must be checked for the exact SM-G530MU and compatible shared components. Existing upstream proprietary-file lists include headers referencing G530FZ and J500H firmware; those references are **not proof** that the binaries are correct for SM-G530MU. Do not substitute them blindly. LYRO does not fabricate proprietary binaries or silently mix regional variants. The build stops when any required vendor makefile is absent.

## 5. Build the candidate

After the phone's model code has been confirmed and matching vendor files are prepared, set LYRO_SAMSUNG_MODEL=SM-G530MU and run tools/check-grand-prime-device.sh.

Then set AOSP_ROOT to an empty or existing LineageOS cm-14.1 checkout location and run tools/build-lyro-grand-prime.sh. The script initializes or checks the LineageOS manifest, adds build/legacy/local_manifests/lyro-grand-prime.xml, syncs the pinned device/kernel projects, verifies the ARMv7 board configuration, checks proprietary vendor files, then selects lyro_gprimeltezt-userdebug and invokes the legacy ROM build.

The package script creates:
- LYRO-OS-Grand-Prime-SM-G530MU-test.zip
- SHA-256 checksum file.
- Exact resolved source manifest.
- Build information that clearly says physical boot is not yet validated.

No ROM ZIP has been built yet.

### Manual GitHub release workflow

The project includes [`.github/workflows/lyro-grand-prime-test.yml`](../.github/workflows/lyro-grand-prime-test.yml). It runs only when manually requested and requires a dedicated self-hosted Linux x86_64 builder labelled `lyro-g530mu-builder`. That machine must have JDK 8, Google's `repo` launcher, the legacy build tools and a persistent LineageOS checkout containing all three correctly sourced vendor sets.

Push-triggered checks validate the workflow and project configuration only. They do **not** compile Android or publish a ROM. The manual build workflow has not been run, and no Grand Prime ROM ZIP is available yet.

## 6. Testing and security

A successful compile does not prove that the phone boots. Physical validation must check display, touch, Wi-Fi, Bluetooth, cellular data/calls, audio, cameras, sensors, charging and sleep/wake on the exact model.

LineageOS 14.1 / Android 7.1.2 is obsolete and does not receive modern Android security patches. Do not consider this experimental port a secure daily-use system. No universal install/flash instructions are provided.

## 7. Separate development targets

- **Modern mobile GSI:** lyro_gsi_arm64-userdebug, Android 17 QPR2, for compatible Project Treble ARM64 devices only. Not for Grand Prime.
- **Emulator:** lyro_x86_64-userdebug, for Android Emulator interface testing only.
