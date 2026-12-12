# LYRO OS architecture

## Product direction

LYRO OS is an AOSP-derived **mobile** operating system with its own visual language, system experience and product identity. The design can take inspiration from the clarity and polish of modern mobile interfaces, but LYRO must use original layouts, icons, sounds, assets and interactions.

## Primary mobile target

The first mobile release target is an **ARM64 Generic System Image (GSI)** based on AOSP's `gsi_arm64` product. This makes a generic system partition for a class of Treble-compatible devices; it does not provide universal phone support.

The GSI reuses the phone's existing device-specific bootloader, kernel, vendor image, radio/modem firmware and recovery. Hardware-specific behavior therefore varies by phone and must be validated for each exact model and regional variant.

## Layers

1. **AOSP platform** — Linux/Android framework, runtime, native services and generic system partition from the pinned AOSP release.
2. **LYRO product layer** — product makefiles, properties, overlays, defaults and system package selection.
3. **LYRO experience** — Home, Setup, branded Settings, lock-screen/Quick Settings polish, notifications and first-party applications.
4. **Device adaptation** — boot/kernel, vendor components, partition layout and hardware-specific services. The first GSI reuses the phone's existing adaptation; a full device port requires a specific supported model.
5. **Validation and updates** — product graph checks, GSI build validation, real-device compatibility tests, signing strategy and OTA infrastructure.

## Development targets

- **Primary:** `lyro_gsi_arm64-userdebug`, AOSP base `gsi_arm64`.
- **Secondary:** x86_64 Goldfish emulator product for internal UI and app development.
- **Future:** device-specific LYRO builds only after selecting and validating an exact phone model.

## Non-goals for the first mobile GSI

- Claiming support for every Android phone.
- Replacing the phone's kernel or modem firmware with generic components.
- Shipping an emulator image as a mobile installer.
- Shipping placeholder applications as if they were functional services.
- Claiming production security or CTS certification for a development build.
