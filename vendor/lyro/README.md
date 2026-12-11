# LYRO OS platform layer

This is the native AOSP product layer for LYRO OS. It is not an Android app
disguised as a system: the product makefiles add LYRO components to an AOSP
system image.

## Current native components

- `products/lyro_x86_64.mk` inherits AOSP's `sdk_phone_x86_64` emulator
  product. That upstream product supplies the emulator board/vendor setup and
  the handheld system components.
- `AndroidProducts.mk` exposes the `lyro_x86_64-userdebug` lunch target.
- `apps/LyroHome/` is LYRO's native HOME activity. It is built by Soong,
  installed as a privileged system_ext app, searches installed launchable
  Android apps and launches them.
- The generic AOSP `Launcher3QuickStep` launcher is removed from this product
  package list so LYRO Home is the only home-screen implementation supplied
  by this product.
- `overlay/frameworks/base/core/res/` overrides verified AOSP DeviceDefault
  palette resources with LYRO colors. AOSP SystemUI and Keyguard remain native
  AOSP components at this stage.

## Build and boot status

The product configuration and launcher integration are present in this
repository. They have not yet been compiled by Soong or booted in an Android
emulator, so no bootable LYRO image is claimed.

A full AOSP checkout and build requires a much larger host than the project's
previous Codespace. The official AOSP requirements currently specify at least
400 GB free disk space and 64 GB RAM. Do not start a full sync/build in the
small development Codespace.

## Integration

Use `tools/integrate-into-aosp.sh` from an existing, matching AOSP source
checkout. It copies `vendor/lyro`, loads the AOSP build environment and selects
`lyro_x86_64-userdebug`. Pass `--build` only from a machine that meets the
official AOSP requirements.

Static CI validation checks XML, launcher wiring, product inheritance and
resource names. It does not replace a real AOSP build or emulator boot test.
