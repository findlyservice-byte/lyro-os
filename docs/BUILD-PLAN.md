# LYRO OS build plan

## Milestone 0 — validate the build host

Record the Codespace OS, CPU architecture, available RAM, free disk space and installed tools. Do not start a full AOSP sync until the host is known to have enough resources.

## Milestone 1 — choose and pin AOSP

Select a stable AOSP release and its exact manifest tag/branch. Record the choice in this repository so builds are reproducible. The release must be checked against current AOSP documentation before use.

## Milestone 2 — establish the virtual product

Create and integrate the LYRO x86_64 product configuration against the selected AOSP release. Build the matching virtual-device target and boot it. Resolve all build and boot errors before adding visual changes.

## Milestone 3 — LYRO experience

Implement the visual system in layers: design tokens and assets, home experience, lock screen, quick settings, notifications, settings and first-party apps. Each feature must be built and tested, not represented by static mockups.

## Milestone 4 — quality and security

Add automated build checks, boot smoke tests, permission reviews, update/signing design and regression testing.

## Milestone 5 — physical-device port

Choose one supported phone only after checking its exact model/variant, bootloader unlock policy, kernel source, device tree and vendor firmware availability. Build and test a device-specific image.

## Build-host warning

AOSP requires a substantial Linux build host and substantial free disk space. GitHub Codespaces resource limits vary by machine type; inspect the actual environment first. If it is insufficient, use a suitable Linux build host rather than pretending a partial build is a complete OS.
