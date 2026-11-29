# ART V4 FAST render record — NIN-057

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Kankuro — Naruto Shippuden. Canon identity lock: young man with purple face paint around eyes and cheeks, dark hood and head covering, dark brown/black outfit with purple seams, forehead protector and puppet scroll strapped on back. Keep face paint and hood readable; no separate puppet character and no effects. Canon image for face paint; roster sprite for Shippuden form; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: defensive palm strike without puppet.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `dfc8ec52155d727ee7a94d639f0237df457d44f80ce793d366c12a74ed52458b`.
- move: 2172x724, sha256 `d64d0864f9fdd64fa891ca943fddbf6d720f13dbbc3eff5a72d302b3df8b60b0`.
- attack: 2172x724, sha256 `1dab5a5478c0e90ed3320e9323dbaab387e57dc65c046a14280007138d235e6f`.
- cast: 2172x724, sha256 `8793589d5fa31ceaa1c04867c97403cc3dc4edb4c999b26889ce2f7c6a6f1def`.

## Incomplete — render service limit

Pending atlases: hit, fall. Those requests returned HTTP 429 `usage_limit_reached`; no pixels were fabricated or reused. This kit is not complete or runtime-ready.
