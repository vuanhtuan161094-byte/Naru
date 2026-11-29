# ART V4 FAST render record — NIN-049

Profile: `ART_V4_FAST_IDENTITY_LOCK_V2`; provider: OpenAI imagegen; model/seed/timestamp not exposed.

## Locked identity

Hinata Hyuga — Naruto Shippuden. Canon identity lock: gentle young woman, slim build, long straight deep navy hair with face-framing fringe, pale lavender Byakugan eyes, lavender hooded jacket, dark leggings, sandals. Keep pale eyes visible, not dark black dots, and preserve long hair. Canon image for face/Byakugan; roster sprite for Shippuden outfit; Shikamaru V4 style only.

The master received three images: direct canon portrait, exact roster sprite/form, and approved Shikamaru V4 style reference (style only). Two independently drawn SE/SW views were reviewed at 96x112 and locked before atlas generation. The canon image establishes face and signature features; roster sprite and form text establish the selected era/costume.

## Action atlases

Each completed action received five images: locked `model.png`; temporary direct-canon + roster pair; temporary SE/SW anchor pair; Shikamaru style reference; and the action motion guide. The pair composites only place existing images side-by-side to respect the five-image reference limit; their hashes are in `production.json`. Top atlas row is independently drawn SE facing screen right, bottom row SW facing screen left. Exactly the contract frame count per row, no mirroring. Same face, proportions, outfit, colors, props and scale throughout. Cast is hand seals only; move is a brisk run; no rig, tween, interpolation, fake frames, VFX, labels, grid lines, scenery or extra characters.

Per-action phases follow `art/factory/CONTRACT.json`. Character-specific physical attack prompt: Gentle Fist palm strike.

## Saved generated source files

- `model.png` (two views); `actual_source_render_count` records saved PNGs.
- idle: 2172x724, sha256 `d17b1ec1c9104c8f24dfa410e0152620345c102c9921f8759b74eb663d8db21e`.
- move: 2172x724, sha256 `8ef40a5fd20186d7eb9152e090821bf3534096937438c8b69c20ecee2e51a29f`.
- attack: 2172x724, sha256 `05796c8aa9b96b6a18975e066636bb3de6cc1249717509bb3bc98aed26e9019d`.
- cast: 2172x724, sha256 `32ed71883395b91fb7f2d53e93d27065548b82ae9a55e25e7ba5bf4c8924b19b`.
- hit: 1774x887, sha256 `f25df2f3c8438f6ef33d625ae29873cf2463371d232f62ab3cae9a15f993ebc7`.
- fall: 1774x887, sha256 `a611eef58023b6747f68bc44a677b5c4c2b0c7f1d0c76870bdd6cc9bff9bb558`.
