# ART V4 FAST render record — NIN-053

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Rock Lee — Naruto Shippuden. Canon identity lock: compact athletic martial artist, straight black bowl cut, very thick expressive eyebrows, wide dark eyes, green jumpsuit with green flak vest, orange leg warmers, bandaged hands and sandals. Preserve his bold brows and distinctive bowl cut; no gate transformation. Canon image for face; roster sprite for Shippuden clothing; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: kick-punch without Eight Gates.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 1774x887, sha256 `a95d48f91e31c9c8ca2501fca0f7e15a49607cec5c4686a64aa14834b99632ee`.
- move: 2172x724, sha256 `82d4f70c03fd10cb3b17e8b71f64e3b9fee0e27385dd94ecef23aae357325b95`.
- attack: 2172x724, sha256 `40eda471803b271a549cd844b99c437bd74ff82e2cbde9ce461a3b2b97c578f9`.
- cast: 2172x724, sha256 `828168d56955301e32e27c29a430b2941eb9028e3219ae828a5af7ecb54912ea`.
- hit: 1774x887, sha256 `7ca07e492741f77e3fb1a8060291d82c197f60e0179788a85c7abceb2df4d62f`.
- fall: 1774x887, sha256 `9da34cc3a9571c78a702572f48f85f233e052a102a442bf4e9968cea3475dbc4`.
