# LYRO OS platform layer

This is the native AOSP product layer for LYRO OS. It adds LYRO components to
an Android system image; it is not an Android app presented as an operating
system.

## Native Android components

- `products/lyro_x86_64.mk` inherits AOSP's `sdk_phone_x86_64` emulator
  product. AOSP supplies the x86_64 emulator board, vendor configuration,
  handheld framework packages, telephony packages and the standard Android
  system shell.
- `AndroidProducts.mk` exposes the `lyro_x86_64-userdebug` lunch target.
- `apps/LyroHome/` is LYRO's native HOME activity. It is built by Soong,
  installed in `system_ext`, searches installed Android launcher apps and
  launches them.
- AOSP `Launcher3QuickStep` remains installed to provide Android's
  Quickstep interaction and fallback recents service. LYRO Home has a higher
  HOME intent priority, so it is selected as the default desktop while
  Quickstep remains available for system navigation.
- `overlay/frameworks/base/core/res/` supplies LYRO's Android
  DeviceDefault theme colors and the generated `default_wallpaper.png`
  resource used by the native Android wallpaper service.
- `overlay/frameworks/base/packages/SystemUI/` customizes the native
  Android status bar, quick-settings colors and Spanish lock-screen strings.
  AOSP SystemUI, Keyguard, authentication and system services remain the
  actual Android implementations.

## Boot and build status

The native product configuration and launcher are in the repository. CI
currently validates the XML resources, product wiring and integration script.
It does not compile AOSP and no bootable LYRO image has yet been produced or
verified.

A full AOSP checkout and build needs a much larger host than the project's
previous Codespace. The official AOSP build environment guidance lists a
minimum of 64 GB RAM and 400 GB free disk space. The small development
Codespace must not be used for a full source sync or build.

## Integration

Use `tools/integrate-into-aosp.sh` from an existing, matching AOSP source
checkout. It checks for the x86_64 phone emulator product and board, copies
`vendor/lyro`, loads the AOSP build environment and selects
`lyro_x86_64-userdebug`.

- No option: integrate and select the target.
- `--check`: run `m nothing` to validate the product and Soong module graph.
- `--build`: start a full AOSP build, but only on a host meeting the official
  hardware requirements.

The integration script also creates the LYRO boot animation and default
wallpaper in the copied product overlay. Both are generated locally from
standard-library Python scripts; the build does not download proprietary
artwork.

Static CI validation does not replace a real AOSP build or emulator boot test.
