# LYRO OS architecture

## Product direction

LYRO OS is an independent mobile operating system with its own visual language, system experience and product identity. The design uses original layouts, icons, sounds, assets and interactions.

## First physical device: Galaxy Grand Prime LTE

The physical handset is confirmed as Samsung Galaxy Grand Prime LTE model **SM-G530MU** (device codename gprimeltezt). The current experimental ROM base is LineageOS 14.1 / Android 7.1.2. No full ROM build or real-device boot test has been completed yet.

The device family uses Qualcomm MSM8916 / Snapdragon 410 hardware. The candidate board configuration is **32-bit ARMv7 / armeabi-v7a**, not the ARM64 generic image. The low-RAM product profile avoids decoding large wallpaper assets in the launcher and uses a smaller app grid on low-memory devices.

The model is confirmed, but proprietary hardware files still need extraction and review. "Galaxy Grand Prime 4G", RAM and storage alone are not enough to identify other regional variants. The current build guard permits only SM-G530MU. Other variants need separately researched device trees, kernel, vendor libraries and partition configuration.

## Why this is not an Android 17 GSI

This Grand Prime generation predates Project Treble. It requires its own boot/kernel configuration, partition layout, legacy device tree and matching vendor implementation. The Android 17 ARM64 GSI build is a separate target for newer Treble devices and must not be used on this phone.

## Layers

1. **Legacy platform base** — LineageOS 14.1 / Android 7.1.2 framework, runtime and native services.
2. **Device adaptation** — Grand Prime LTE device tree, MSM8916 common tree, ARMv7 board config and the matching kernel.
3. **Vendor integration** — proprietary camera, radio, audio, graphics, sensors and firmware libraries from the exact device/stock firmware.
4. **LYRO product layer** — legacy Android.mk package integration, device-specific product makefile, low-RAM properties and boot artwork.
5. **LYRO experience** — Home, Setup, branded Settings and first-party applications.
6. **Validation** — exact model gate, full compile, ROM ZIP integrity, first boot and per-hardware testing.

## Development targets

- **Primary physical-device candidate:** lyro_gprimeltezt-userdebug, model SM-G530MU, 32-bit ARM.
- **Separate modern mobile target:** lyro_gsi_arm64-userdebug for compatible Project Treble phones.
- **Secondary development target:** x86_64 Goldfish emulator for UI/app testing only.

## Non-goals

- Claiming every Grand Prime 4G variant is supported.
- Installing an Android 17 ARM64 GSI on this legacy handset.
- Replacing the device's bootloader or kernel with generic components.
- Publishing a ROM before exact model, build, boot and basic hardware functions are verified.
- Describing Android 7.1.2 as secure or suitable for daily use.
