# ART V4 FAST render record — NIN-062

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Deidara — Naruto Shippuden. Canon identity lock: slim young man, long blonde side-swept hair covering one eye, one visible blue eye, Akatsuki black cloak with red clouds, forehead protector with a slash, and small clay-mouth details on palms when visible. Keep his asymmetrical fringe and cloak; no explosions or VFX. Canon image for face/hair; roster sprite for form/colors; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: palm strike without explosive clay.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `adc665c64537a9e99ea39e35d4362c9d9ae038f0118f50b9c86cc3c2f75debcd`.
- attack: 2172x724, sha256 `d8e4e79a61a4e2bf7b0f79905c022361b84ac44def4f73d64356306e28281a6d`.
- cast: 2172x724, sha256 `730b0c10f42ff5c17091912d7caa36fc30143a04aca029e7ed1b9678684d2fc0`.
- fall: 1774x887, sha256 `8e2f36081d7d71bd91e93eee6f5be69477adb5f7bd03f05ad4e3d91ff2001469`.

## Incomplete — render service limit

Pending atlases: move, hit. Those requests returned HTTP 429 `usage_limit_reached`; no pixels were fabricated or reused. This kit is not complete or runtime-ready.
