# ART V4 FAST render record — NIN-052

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Neji Hyuga — Naruto Shippuden. Canon identity lock: lean young man, long straight dark brown hair with parted fringe, pale lavender Byakugan eyes, composed focused face, beige/light lavender jacket over dark undershirt, dark pants, Konoha forehead protector and sandals. Keep long hair and pale eyes distinct from Hinata. Canon image for face/hair; roster sprite for selected form; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: precise Gentle Fist palm strike.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `7012c02ccc88323284aadbf448c7c1f3cb28a4b831b878f4a179400c0cb273c3`.
- move: 2172x724, sha256 `2a3719a7e92caf60b0bc366d1c7afd3bde26da3c9a4c3a9ebe42a489b8e3e51a`.
- attack: 2172x724, sha256 `1d6343fc536d6215df93d6cb9b25462e989f80c9db3dc7c0a7d4c7a384b29918`.
- cast: 2172x724, sha256 `52538cea91961017e9a125925f1528fe8c0adef024fbee08e3d409bd21fa6805`.
- hit: 1774x887, sha256 `86bdb3ac8cde973aebf3ed9fc0f114bb6d15020b8d066e69463fe9fb71006060`.
- fall: 1774x887, sha256 `a5a84c5c7f5d19395ec369af45761ef652884974787a3efbdb1f3d58ff53370e`.
