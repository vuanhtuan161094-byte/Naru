# ART V4 FAST render record — NIN-051

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Shino Aburame — Naruto Shippuden. Canon identity lock: lean young man, eyes hidden behind small dark round sunglasses, high collar covering the lower face, brown/grey hooded coat, forehead protector and sandals; reserved posture. Preserve his covered face and sunglasses; no insects or VFX. Canon image for silhouette; roster sprite for selected era; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: defensive shove or short palm strike, no insects.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `d271978c9b506469eb6b5dd4da838d8f044be9b2454a213a577ce9515a89e181`.
- move: 2172x724, sha256 `9a660d6a94f2ea012ddf6016914128062bb0d7f767bcc8a2f76fc6cc39fa87a1`.
- attack: 2172x724, sha256 `cc484d9336e65aa38e83a58b4b22e99bfcfc9a7d0a43030f440d8b8c9e6dca1d`.
- cast: 2172x724, sha256 `40257f3dc027ba9743e8d34c311bd91667b7130d4e2bae399e76235ba0b9128c`.
- hit: 1774x887, sha256 `10c927483cb27ad50614125f84d0bdcccc1f3e3d9212c08b2e56b2df4b575a85`.
- fall: 1774x887, sha256 `2da55dfe574b416c9913b39eab79711f5a4cb40766fa28d73adad589e25d0b03`.
