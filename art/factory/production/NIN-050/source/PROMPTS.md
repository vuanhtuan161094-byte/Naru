# ART V4 FAST render record — NIN-050

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Kiba Inuzuka — Naruto Shippuden. Canon identity lock: athletic young man, unruly brown hair, red fang markings on both cheeks, sharp eyes, grey high-collar/fur-trimmed hooded jacket, dark pants, headband and sandals. Keep the red cheek marks and fur collar as key identity. One character only; no Akamaru companion as a separate figure in this roster sprite. Canon image for face/marks; roster sprite for form; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: claw-hand or close-range punch, no Akamaru.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `456c6a316fc388d817e75ee4c5fa6b6f84d4ba2156f36d03e2ef096d9cb9fd41`.
- move: 2172x724, sha256 `d45c89f44a4cf562b3f3dcf922fe121331d84aa973256e985f1d1613a162ac0b`.
- attack: 2172x724, sha256 `749684d84dd567b21042d32527353d1e649136322f4d7ddd4db6974fb4f26cbe`.
- cast: 2172x724, sha256 `f4f0f17cd58b04f8a3d4d9238360b1407870e86d797ef3c667855dc76ac7d5bb`.
- hit: 1774x887, sha256 `c36be1b282f3662c2e231e1c54898ecf7efc1826bc5871b444ce980575317c1d`.
- fall: 1774x887, sha256 `45de2987c097486975c7d1fc1036c04a47608c359d7b6e59a396834c674e9d79`.
