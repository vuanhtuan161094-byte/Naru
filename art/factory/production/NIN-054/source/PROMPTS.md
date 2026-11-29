# ART V4 FAST render record — NIN-054

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Tenten — Naruto Shippuden. Canon identity lock: athletic young woman, dark brown hair in two round buns with straight bangs, brown eyes, red sleeveless qipao-style tunic with cream trim, dark leggings/shorts, white arm wraps, Konoha forehead protector and scroll on back. Keep her feminine face and twin buns; no thrown weapons or VFX. Canon image for face; roster sprite for form; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: controlled weapon-hand strike without a thrown projectile.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 1774x887, sha256 `2d8625f90400bbfd57fa73ac305dd0e493b99ef1d41cd15b7dfb137061c3d803`.
- move: 2172x724, sha256 `d53cd58b41c39b4469f31f663b98859f57027ecead86e2ca94820fc719fb35a9`.
- attack: 2172x724, sha256 `591050c96b1e3df92b5e5b0231d1abe9744aae4d99cdf42dddba7fcff5368ae7`.
- cast: 2172x724, sha256 `be149560152007d5b4fe24d9772d045bd1b154f5d20c55c38e4dfe1420ba1d7c`.
- fall: 1774x887, sha256 `fa1933523464628c3dfa84fa2c3b4986dfe1a2d9ea2d24d58e69fe969ebe14a2`.

## Incomplete — render service limit

Pending atlases: hit. Those requests returned HTTP 429 `usage_limit_reached`; no pixels were fabricated or reused. This kit is not complete or runtime-ready.
