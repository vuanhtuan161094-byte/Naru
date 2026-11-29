# ART V4 FAST render record — NIN-056

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Temari — Naruto Shippuden. Canon identity lock: tall athletic woman, blonde hair in four tied sections, green eyes, confident stern expression, purple sleeveless outfit over mesh, dark shorts, Konoha/Sand forehead protector as in the roster, and large closed folding fan strapped diagonally across back. Fan is an identity prop, not an effect; no wind VFX. Canon image for face/hair; roster sprite for form; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: physical kick or fan-handle strike without wind.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `ca59afa7ae9d7963e0fc20f9c3a848ed84e3da4c483e36673df19b8eb4d3b841`.
- fall: 1774x887, sha256 `a4eb2665178bfc9e26a52faa86156da9a4e65a1fe9c6bc9a35b9f7e818a00608`.

## Incomplete — render service limit

Pending atlases: move, attack, cast, hit. Those requests returned HTTP 429 `usage_limit_reached`; no pixels were fabricated or reused. This kit is not complete or runtime-ready.
