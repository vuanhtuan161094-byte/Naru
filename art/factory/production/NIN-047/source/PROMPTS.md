# ART V4 FAST render record — NIN-047

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Choji Akimichi — Naruto Shippuden. Canon identity lock: unmistakably broad, heavyset Akimichi build with rounded torso and thick cheeks/limbs; brown spiky hair, spiral cheek marks, Konoha forehead protector, red/orange armor vest over dark undershirt, dark pants and sandals. Keep him visibly chubby, not a slim default ninja. Use canon image for face and swirl marks; roster sprite for selected form/colors; Shikamaru V4 only for style.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: grounded heavy punch.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `621c2034909eba6865ffc317eb4c7620f053817c714330b358716cf28b5ae65d`.
- move: 2172x724, sha256 `58c61b2ad5de461f98d8fcd8540ef4051e71b630c621ce945f7e9aea0f0b89f5`.
- attack: 2172x724, sha256 `2dc7bde579e8f45a951432dfd9496d4e302b835d9565a6884da6d4f2bbb017d4`.
- cast: 2172x724, sha256 `fce3edd299f58f0232c92c739872bf05fc4d6d81a32337bb9cffece04b0a9c85`.
- hit: 1774x887, sha256 `82fb61db1e1981714c814b135cc09ff32ce0e4985d97cd376479c677e9989cbf`.
- fall: 1774x887, sha256 `eec99dd34dcac1e97389b9aca58316d879112ad92c69a35f1430b00d2a95a46e`.
