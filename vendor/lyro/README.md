# LYRO platform layer

This directory contains the first LYRO product definition, native launcher and
framework resource overlay for an Android Open Source Project (AOSP) build.

## Current implementation

- `products/lyro_x86_64.mk` defines the first virtual-device product from the
  AOSP x86_64 emulator base and adds the standard handheld app set.
- `apps/LyroHome/` is a native Android HOME activity installed as a privileged
  system app. It lists and launches installed Android applications.
- `overlay/frameworks/base/core/res/` supplies LYRO colors for AOSP's native
  DeviceDefault themes, including dark and light surfaces and accent colors.
- `AndroidProducts.mk` registers `lyro_x86_64-userdebug` as a lunch target.

## Build status

This is an AOSP product layer, not a complete copy of the Android source tree.
It still needs to be integrated into a matching AOSP checkout, compiled and
boot-tested on the x86_64 emulator. No bootable LYRO image has been produced
or verified yet.

The development Codespace previously checked for this project does not have
enough free disk space or memory for a full AOSP sync and build. Do not start
a full source sync or build in that environment.

## Integration principles

1. Keep LYRO changes separate from upstream AOSP wherever practical.
2. Prefer supported product configuration and resource overlays to framework
   source patches.
3. Preserve Android platform services and only customize their supported
   resources.
4. Do not include proprietary assets or services without permission.
