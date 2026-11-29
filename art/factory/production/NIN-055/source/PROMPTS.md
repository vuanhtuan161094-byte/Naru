# ART V4 FAST render record — NIN-055

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Gaara (Kazekage) — Naruto Shippuden. Canon identity lock: pale young man, short rust-red hair, turquoise-green eyes with dark eyeliner, clear 愛 mark centered on forehead, dark red Kazekage robe and large tan sand gourd strapped to back. Keep the mark, gourd and calm severe face visible; broad but not bulky. No sand effects. Canon image for face/mark; roster sprite for Kazekage form/colors; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: grounded palm strike without sand.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2010x782, sha256 `516ee98b9aeaa9dfd95e01720ff3f340ba6083366ddff782387c873fb0869119`.
- move: 2172x724, sha256 `15795e7fd41c385acac04e1de735d837184577464f7ab0b1ee7a666bfa956838`.
- attack: 2172x724, sha256 `3f87aff348566f71816f27a8a5923a7df0224e5f602cdf8eb8d557c52d6dc715`.
- cast: 1774x887, sha256 `9caf959603a16a374cca9167fbca53c27723ec4ff593f0ed767c4ad2fa26036b`.
- hit: 1774x887, sha256 `30b70156b8088d341f477f6dbfeb31f4e22464248ea26d82d69492e6f82ffe5e`.
- fall: 1774x887, sha256 `227d5f2798d5c4f07ca0412ef0b40d91054469076d546e566e3b2656ae8ea228`.
