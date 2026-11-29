# ART V4 FAST render record — NIN-039

Provider: OpenAI imagegen (model/seed/time not exposed). Source images are newly generated; status: `RECREATED`.

## Identity lock

Tayuya — Naruto Part I. Canon and visual anchors: young woman; pale skin; short vivid red hair and sharp eyes; Sound Four forehead protector; distinctive dark red/purple outfit and flute; keep feminine face and compact build; flute may appear as her signature prop, no curse-mark transformation or VFX. Use the local roster sprite to lock form/colors, this direct canon image to lock identity, and Shikamaru V4 only for rendering style.

The locked model and direct canon/roster references define identity and form. `art/factory/production/NIN-007/source/model.png` is used only for linework, expressive eyes, proportions, shading and detail density. It does not provide this character's face or body. The model contains independently authored SE (screen-right) and SW (screen-left) views.

## Action atlas input set

Each action received five images: `source/model.png`; a temporary pair composite showing the direct canon image beside `source/identity_reference.png`; a temporary pair composite of the locked SE and SW model anchors; the approved Shikamaru style reference; and the matching `source/guides/<action>_motion_guide.png`. The composites only arrange existing images for the generator's five-reference input limit; no art was added or painted over. SHA256, dimensions, and source paths are recorded in `source/production.json`.

Shared instruction: create two independently authored rows, SE facing screen right then SW facing screen left, with one chronological pose per cell and the exact V4 frame count. Keep the character's locked identity, costume, proportions, color, camera, and style consistent. Transparent background, full isolated figure, safe gutters, no mirror, rig, tween, interpolation, extra characters, VFX, labels, grid lines, scenery, or shadows. Follow the matching motion guide and phases in `art/factory/CONTRACT.json`. Cast is hand seals only; `move` is the runtime-compatible name for one brisk run loop.

## Per-action motion

- `idle` (6 per direction): calm guard and subtle breathing.
- `move` (8 per direction): brisk ninja run with alternating contacts and drives.
- `attack` (6 per direction): physical close-range strike using the character's established silhouette; no effects.
- `cast` (6 per direction): hand-seal sequence only.
- `hit` (4 per direction): impact reaction, recoil, stagger, partial recovery.
- `fall` (4 per direction): balance lost, knees buckle, ground contact, down; full silhouette kept in frame for variable-width extraction.

For this character, follow the specific identity/action constraints in `identity_traits.txt` and the recorded source prompt history.

## Render inventory

One locked model and six action atlases: seven saved generated PNGs, 68 authored cels, 12 clips and 13 runtime assets. No existing character assets were rerendered.

Note: the first `attack` generation request was rejected by the safety filter. One harmless non-contact training-strike prompt was accepted and produced the saved atlas. This is recorded in `production.json`; there was no additional saved render.
