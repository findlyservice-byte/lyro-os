# LYRO OS build plan

## Milestone 0 — validate the build host

**Completed.** The available Codespace host was inspected before attempting an AOSP sync:

- Linux x86_64, 4 logical CPUs.
- About 15 GiB RAM.
- 32 GiB workspace volume with roughly 12 GiB free at inspection time.

This is adequate for editing the LYRO product layer and running small Android SDK checks, but not for a full AOSP checkout and system build. Do not start a full source sync on this host.

## Milestone 1 — pin the AOSP source

**Completed.** The first LYRO target is pinned to **Android 17 QPR2**, branch `android17-qpr2-release`, API level 37.2. The exact manifest URL and branch are recorded in `build/aosp-source.env`.

Create the AOSP workspace on a suitably provisioned Linux host:

```bash
source build/aosp-source.env
repo init -u "$AOSP_MANIFEST_URL" -b "$AOSP_MANIFEST_BRANCH" --partial-clone -c
repo sync -c -j4
```

The integration script reads the same configuration and refuses to proceed when the checkout's default manifest branch does not match the pinned branch.

## Milestone 2 — establish the virtual product

**In progress.** The repository contains the LYRO x86_64 product makefiles, native app registration, resource overlays, boot animation, wallpaper and integration script.

Still required:

1. Run `tools/integrate-into-aosp.sh --check` against a complete Android 17 QPR2 checkout.
2. Resolve any Soong, product or resource errors reported by the real AOSP build graph.
3. Build `lyro_x86_64-userdebug`, boot the resulting emulator image and run `tools/verify-lyro-boot.sh`.

Static repository checks are not a replacement for these steps.

## Milestone 3 — LYRO experience

**In progress.** Already implemented in the LYRO product layer:

- Original LYRO dark palette, generated boot animation and default/lock-screen wallpaper.
- Native first-run setup flow.
- LYRO home screen with clock, date, app discovery, search and launch.
- Branded Settings hub with functional Android settings intents and original line icons.
- Initial SystemUI color and Quick Settings tile-order overlays.
- Gesture-navigation defaults.

Still to build and validate in the actual AOSP image: deeper lock-screen customization, notification shade and Quick Settings polish, first-party apps and consistent interaction/animation behavior.

## Milestone 4 — quality and security

Static CI validation, resource-name checks and Java/resource compilation are in place. The Android emulator test is being hardened to verify the first-run flow, HOME resolution, Settings launch and back navigation. Do not mark the test as passed until its workflow run is green.

Before any release, add permission review, signing and update design, compatibility tests, and regression testing on the built system image.

## Milestone 5 — physical-device port

Not started. Choose one supported phone only after checking its exact model and variant, bootloader unlock policy, kernel source, device tree and required vendor components. No physical-device compatibility is claimed yet.

## Build-host warning

AOSP builds require far more resources than the available Codespace. The integration script performs a preflight check before a full build and will stop rather than begin a build on an undersized host.
