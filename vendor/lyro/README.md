# LYRO platform layer

This directory is reserved for LYRO's product configuration, resource overlays and platform integration.

Current status: **scaffold only**. These files are not yet a complete Android product and cannot produce a bootable image by themselves.

## Planned contents

- `products/` — LYRO product makefiles and product registration.
- `overlay/` — resource overlays for approved system UI customisations.
- `permissions/` — only the platform permissions and allowlists actually required.
- `config/` — LYRO defaults and configuration, with upstream-compatible licensing.

## Integration rules

1. Start from a documented AOSP release and a supported virtual-device target.
2. Keep LYRO changes separate from upstream AOSP wherever practical.
3. Prefer resource overlays and supported product configuration over invasive framework patches.
4. Document every framework modification and its reason.
5. Verify that each setting and control is backed by a real platform capability.
6. Do not add proprietary or third-party assets without permission and compatible licensing.

No product makefile is added until the exact AOSP manifest and virtual-device target are checked against the selected source tree.
