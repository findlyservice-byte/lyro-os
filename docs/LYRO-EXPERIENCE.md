# LYRO OS — Experience specification

Status: product and interface specification; not yet integrated into an AOSP build.

## Product principles

- **Own identity:** LYRO OS has its own visual language, names, icons, sounds and interaction patterns.
- **Clarity first:** important actions are easy to find; avoid decorative clutter.
- **Consistent motion:** transitions should communicate state changes and remain smooth on supported hardware.
- **Privacy by default:** permissions are understandable, visible and controllable.
- **Accessible:** readable contrast, scalable text, clear focus states and reduced-motion support.
- **Honest system UI:** system status, battery, network, permissions and errors must reflect real device state.

## First target

The first target is a virtual x86_64 phone. A physical phone is a later milestone after hardware compatibility is known.

## Main system surfaces

1. **Boot experience** — LYRO wordmark, restrained animation and clear boot/recovery states.
2. **Lock screen** — time, date, notifications and quick access to essential controls.
3. **Home** — original LYRO launcher, app grid, dock, widgets and search.
4. **Quick controls** — network, Wi-Fi, Bluetooth, brightness, sound and other supported toggles.
5. **Notifications** — grouped alerts, privacy-conscious lock-screen display and notification settings.
6. **Settings** — searchable settings with clear categories, device information, display, sound, privacy, security and updates.
7. **Multitasking** — recent apps and predictable app switching.
8. **Setup flow** — language, accessibility, network, privacy choices and device setup.

## Visual direction

- Dark and light themes.
- Deep graphite and soft neutral surfaces, with a distinctive LYRO accent colour.
- Clear typography and generous spacing.
- Rounded geometry used consistently, not excessively.
- Subtle depth and motion; no imitation of another company's logos, assets or proprietary screens.

Exact colours, typography, icon grid and motion timings will be recorded in design tokens before implementation.

## Engineering boundaries

- The launcher is only one part of the experience; it does not make an app into an operating system.
- System bars, lock screen, notifications, permissions, settings and boot flow require platform-level integration.
- Every visual control must connect to a real Android framework or system service. No fake toggles or simulated system status.
- Changes must preserve AOSP licensing notices and upstream attribution.

## Acceptance checks for the first interface milestone

- Every screen has a defined purpose and navigation path.
- Light and dark themes remain legible.
- Essential controls have loading, unavailable and error states.
- Accessibility labels and focus navigation are defined.
- No screen uses placeholder controls that appear functional but do nothing.
