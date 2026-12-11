# LYRO OS architecture

## Product direction

LYRO OS is an AOSP-derived mobile operating system with its own visual language, system experience and product identity. The design may take inspiration from the clarity and polish of iOS, but LYRO must use original layouts, icons, sounds, assets and interaction details.

## Layers

1. **AOSP platform** — Linux kernel, Android runtime, framework, native services and compatibility layer supplied by the selected AOSP release and target device.
2. **LYRO product layer** — product makefiles, product properties, default configuration, overlays and system package selection.
3. **LYRO experience** — home experience, lock screen, quick settings, notifications, settings surfaces, system sounds and first-party applications.
4. **Device adaptation** — board configuration, kernel, vendor blobs and hardware-specific services for each supported phone.
5. **Validation and updates** — emulator tests, compatibility checks, signing strategy and OTA infrastructure.

## Development targets

- **First:** x86_64 virtual device, to prove the product layer can be built and booted.
- **Later:** one explicitly selected physical phone. Hardware support must not be promised until its bootloader, kernel, device tree and vendor requirements are verified.

## Non-goals for the first milestone

- Replacing Android's kernel or rewriting the Android framework.
- Claiming support for every Android phone.
- Building an app-only launcher and calling it an operating system.
- Shipping placeholder features as if they were functional.
