# LYRO OS — Samsung Galaxy Grand Prime LTE

## Device status

**Experimental candidate only. No ROM has been built or boot-tested.**

The commercial name "Galaxy Grand Prime 4G" is not a unique hardware identifier. Samsung shipped several regional model codes and board variants. A ROM for one variant must not be installed on another.

The first researched candidate is **SM-G530FZ**, codename **gprimeltexx**. The LineageOS 14.1 device tree identifies that exact model and inherits the shared Grand Prime LTE / Qualcomm MSM8916 configuration:

- [Device-specific tree for SM-G530FZ](https://github.com/LineageOS/android_device_samsung_gprimeltexx)
- [Shared Grand Prime LTE device tree](https://github.com/LineageOS/android_device_samsung_gprimelte-common)
- [Shared Qualcomm MSM8916 device tree](https://github.com/LineageOS/android_device_samsung_msm8916-common)
- [MSM8916 kernel](https://github.com/LineageOS/android_kernel_samsung_msm8916)

The common device tree documents the Snapdragon 410 (MSM8916), Adreno 306, 1 GB / 1.5 GB RAM variants and 8 GB storage. The SM-G530FZ product definition sets the device codename and exact model identifier. The shared Samsung Qualcomm board configuration selects **32-bit ARM / armeabi-v7a / ARMv7-A NEON**, despite the Snapdragon 410 CPU cores themselves being capable of 64-bit operation.

## Why the Android 17 GSI is not the right build

This handset family predates Project Treble. An Android 17 ARM64 GSI cannot simply replace its original system partition: the phone needs its own legacy boot/kernel configuration, partition layout, hardware device tree and matching vendor libraries.

For the researched SM-G530FZ candidate, the available device-specific base is **LineageOS 14.1 (Android 7.1.2)**. LYRO is being prepared as a lightweight device-specific product on that base, not as the modern GSI used for newer Treble phones.

## Variant safety gate

The build scripts accept only:

- Model: **SM-G530FZ**
- Device: **gprimeltexx**
- Build target: **lyro_gprimeltexx-userdebug**
- Architecture: **arm / armeabi-v7a**

Before building, set the environment variable LYRO_SAMSUNG_MODEL to SM-G530FZ. If the real phone reports any other model code (for example SM-G530Y, SM-G530M, SM-G530H or another regional variant), the build script stops. A separate device tree and kernel/vendor validation would be needed for that variant.

Find the code under **Settings → About phone → Model number**. The marketing name, RAM and storage are not enough to safely select a firmware image.

## Build preparation

1. Use a Linux x86_64 build host with JDK 8 and Google's repo tool.
2. Set LYRO_SAMSUNG_MODEL=SM-G530FZ.
3. Run bash tools/check-grand-prime-device.sh.
4. Prepare matching proprietary vendor files from the exact supported phone/stock firmware. The build intentionally stops when vendor/samsung/gprimeltexx/gprimeltexx-vendor.mk is absent.
5. Run bash tools/build-lyro-grand-prime.sh.

The pinned local manifest contains the LineageOS 14.1 device trees and kernel. The project does not copy proprietary binaries into this repository.

## Limits

Android 7.1.2 is an old, unsupported platform with outdated security patches. Even after a successful compile, the image would be an experimental learning build, not a secure daily-use system. No install/flash instructions should be followed until the exact model is confirmed, the resulting ZIP is inspected, and the ROM boots on that exact phone with Wi-Fi, mobile network, audio, cameras, sensors, charging and sleep/wake tested.
