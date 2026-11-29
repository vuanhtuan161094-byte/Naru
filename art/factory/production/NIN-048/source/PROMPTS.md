# ART V4 FAST render record — NIN-048

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Ino Yamanaka — Naruto Shippuden. Canon identity lock: young woman, slim athletic build, long blonde hair in a high ponytail with side fringe, blue eyes, confident expression, purple sleeveless top, mesh underlayer/arm guards, dark shorts, pouch and sandals. Preserve feminine face and ponytail; do not reuse Hinata or Tenten face. Canon image for face/hair; roster sprite for form and palette; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: light fast close-range strike.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `cfdac4622d85aedba404bd1f4b485934913c78293323edbe7f6ee74ef6b2f13f`.
- move: 2172x724, sha256 `7af0a6cba4ca07a03002692f191fddb03247df279769397921a4bf10aa17c783`.
- attack: 2172x724, sha256 `467367042c52328fe4dc140654b572dd0ea0d629e1121753cbc38f4901614f22`.
- cast: 2172x724, sha256 `f2e55e3e8746aa0c8ebf11c9980a2dfb189a4149dc04852c52e213efc630f75a`.
- hit: 1774x887, sha256 `22d1e324c1d3416715cb6b0c01824106f39cb4a8f2f1921ec068852d4a1b1887`.
- fall: 1774x887, sha256 `4112083f699ec7b42f6a48c1872454537d6f9c6ea78f84310746e5a8d35b76f1`.
