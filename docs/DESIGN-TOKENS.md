# LYRO OS — Initial design tokens

Status: initial proposal for review; values are design decisions, not implemented Android resources yet.

## Identity

LYRO should feel calm, precise and premium. It may take inspiration from the clarity of modern mobile interfaces, but it must use original LYRO branding, layouts and assets.

## Colour palette

| Token | Value | Intended use |
|---|---|---|
| Background / dark | #0B0D12 | Main dark surfaces |
| Surface / dark | #151923 | Cards and panels |
| Elevated / dark | #1D2330 | Menus and elevated surfaces |
| Text / primary dark | #F5F7FA | Main text on dark surfaces |
| Text / secondary dark | #A7B0C0 | Supporting text on dark surfaces |
| Background / light | #F5F6F8 | Main light surfaces |
| Surface / light | #FFFFFF | Cards and panels |
| Text / primary light | #171B24 | Main text on light surfaces |
| Text / secondary light | #626B7A | Supporting text on light surfaces |
| LYRO accent | #7567F8 | Brand accent and selected states |
| Accent pressed | #6254E5 | Pressed accent controls |
| Success | #35A879 | Successful states |
| Warning | #E3A23B | Warnings |
| Error | #D95C66 | Errors |

Colour use must preserve accessible contrast. Semantic status colours must never be the only way information is communicated.

## Typography

- Primary family: system sans-serif until a licensed font is selected.
- Screen titles: 28–32sp, medium/semibold.
- Section titles: 20–22sp, medium.
- Body: 16sp, regular.
- Supporting labels: 14sp, regular.
- Compact metadata: 12sp, regular.
- Respect system font scaling and accessibility settings.

## Spacing

Use a 4dp base grid:

- 4dp — tight icon/text spacing.
- 8dp — compact internal spacing.
- 12dp — small component spacing.
- 16dp — standard screen padding.
- 24dp — section spacing.
- 32dp — major layout separation.

## Shape

- Small controls: 10dp radius.
- Standard cards: 16dp radius.
- Large sheets and dialogs: 24dp radius.
- Pills only for compact tags and intentionally pill-shaped controls.

## Motion

- Short feedback: 120–160ms.
- Standard transition: 200–260ms.
- Large surface transition: 280–340ms.
- Prefer subtle fades and translations; avoid motion that delays essential actions.
- Respect Android's reduced-motion and animator settings.

## Rules

1. These values are the first design proposal and may change after the first emulator screenshots.
2. Keep tokens centralised; do not scatter arbitrary colour and radius values through components.
3. Check both light and dark themes.
4. Test text scaling, contrast, touch target size and reduced motion.
5. Do not claim a token is implemented until it exists in the Android resource or code layer.
