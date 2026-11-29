# Total game finalization checkpoint — 2026-11-29

## Exact-SHA evidence

Branch `product/total-game-completion`, tested code SHA `e98b705a2cfb7ad9ec837a940673c213c438ec13`. [Godot DEV CI 46263944267](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46263944267) succeeded on this exact SHA, including Godot 4.4.1 runtime gates, Web export, browser play, Xvfb video capture and earned-only 90-day progression with strict reload. A documentation checkpoint may be committed after this run; no gameplay code changed after the tested SHA.

Artifacts (30-day Actions retention): [Web DEV + offline power Wiki](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46263944267/artifacts/15311900940), [20-screen Web runtime screenshots](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46263944267/artifacts/15312245257), [native Godot 6v6 video and combat logs](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46263944267/artifacts/15312290221), [QA logs including 90-day ledger](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46263944267/artifacts/15312757428). Web checksum manifest verified. Native MP4: H.264, 1280×720, 20 fps, 24 s, SHA256 `e7c897d996444b2006513886f56754cfead33e3a5be399225ada8d891065e504`.

## Observed product state

- Static data audit: 144 ninjas, 1,152 skills, 54 forms, 12 combos, 78 stats, 150 resources, 30 buildings, 63 recipes, 120 stages and 1,152 contracts; no duplicate IDs, missing references, wrong owners or ninja skill-count mismatches. This is structural validation, not full effect, canon or balance certification.
- Earned-only 90-day runtime: 120/120 campaign clears, 150/150 resources seen, 63/63 recipes settled, 142 ninjas owned, 11 contracts, 55 gear items, one boss replay, five beast attempts and five beasts captured/bound; no missing resources or recipes. Defended territory wins 7/7 attempts, frontier captures 3, and the run had zero progression stalls/watchdogs. Primary JSON round-trip and reload passed for 22 state fields.
- The V13 controlled runtime ledger recorded actual stat/typed receipts for 467/677 eligible passive IDs (401 stat, 66 typed), seven additional event-only receipts, and no receipt for 203 IDs. Four of 12 combos emitted actual combo receipts. Form fixtures activated 47/54 forms and empowered 30. These scoped receipts do not certify all semantics.
- Browser smoke completed real navigation, save/recruit/train/build/formation/battle interactions, 960×540 touch, and art import. The probe visited 20 screen IDs. The Web build embeds the exact approved P3 pack (224 textures; pack source SHA256 `a0d34b650e4569ac22fe643d242e75296f5e79ecf29a45c259b8c2c0577a657e`) and Sasuke V3 overlay SHA256 `51859f9b5db8951bdbb57489c447f23e837eaac11423727c4458a28944c84c2f`.

## Remaining gates

- Roster: 142/144 owned in the 90-day path; natural acquisition of the remaining two is not yet evidenced. Beasts: five of nine were captured and bound; four remain unobserved in this run.
- Combat depth: 203 eligible passive IDs lack an actual receipt; only four combos have actual receipts and seven forms were not activated in the fixture. V13 also recorded losses in candidate STG-080/STG-120 rotations. Organic campaign cleared all 120 stages, but this does not certify every team or balance state.
- Art: the selected R16 ledger has 49 kits, 45 historical pack passes, 38 historical runtime receipts and zero owner-accepted candidates. Four selected kits are still missing atlases. This ledger does not replace the separately owner-approved public P3 pack. The public pack covers 12 character identities, not the complete 144-ninja roster. Do not promote pending R16 candidates or private review art.
- Canon/source gates: retain the 186 passive source gates, era/reflection/Daemon holds and explicit fallbacks. Static catalog statuses are not canon verification. Do not invent effects or clear holds to improve coverage counts.
- Product acceptance remains DEV: no release/Pages deployment, complete 144-character production art, full 864-passive effect validation, all 9-beast organic capture, all combo/form runtime semantics, complete mobile/desktop physical QA or full numerical balance certification.

Keep work on this branch. No merge, force-push, cross-branch overwrite, Codex Cloud or public release without separate authorization. Do not edit tests to conceal these gaps.
