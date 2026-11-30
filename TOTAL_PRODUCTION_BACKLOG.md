# Naruto RPG — finalization checkpoint (2026-11-30)

Keep working on `product/total-game-completion`. This checkpoint is not product completion. No merge, force-push, public release, cross-branch overwrite, or unapproved art promotion.

## Last committed exact-SHA evidence

Commit `b3b4293fdd76c3ce103c9a9cd963e3a21c463ec4`; [Godot DEV CI 46342773495](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46342773495) passed on that exact SHA. The run covered registry and world transactions, combat and power fixtures, Web export/browser smoke, Xvfb combat recording, earned-only 90-day progress, and strict reload.

- [Web DEV + offline Power Wiki](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46342773495/artifacts/15343657132). Multi-file self-contained Web export; extract the full folder, run `python -m http.server 8000`, then open `http://localhost:8000/index.html`. Do not use `file://`.
- [Runtime screenshots](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46342773495/artifacts/15343806573).
- [Native Godot 6v6 video and logs](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46342773495/artifacts/15343876345). H.264, 1280×720, 20 fps, 24 s; SHA256 `3be163e23772989953d241268511525ce3e73a9520979d51519379642b83c292`.
- [QA logs, including the 90-day ledger and strict reload](https://github.com/vuanhtuan161094-byte/Naru/actions/runs/46342773495/artifacts/15345407679).

## Observed state and evidence limits

- The earned-only 90-day run cleared 120/120 stages, saw 150/150 resources, settled 63/63 recipes, owned 142/144 ninja, held 11 summons and 55 gear instances, and captured/bound 5/9 beasts. It recorded no progression stall or watchdog; strict reload reconciled 22 state fields. This is an observed play path, not proof that the unowned roster or four unobserved beasts are unreachable.
- E1 verified a targeted fragment-shop path for all 144 ninja using controlled currency (`organic_acquisition=false`). The current player path still needs a natural endgame collection observation and a review of fragment-currency yield.
- The branch's shared battle UI captures a beast through the common Combat screen; result-save retry and interrupted-seal refund are wired. The current working tree upgrades the focused fixture to run and reload all nine through shared combat with controlled seals and a high-power test ninja; this demonstrates mechanic coverage, not organic capture timing.
- Player-facing UI changes are committed at `b255c9de` (Leaf Village center and interactive building entrances), `24ec4f18` (character-centered growth), `78be1bc3` (single-pull character reveal), `f799ccb5` / `0260e22c` (parent-screen return navigation), and `b8babdee` (inventory categories and truthful capacity display). Runtime screen evidence from `b3b4293` shows the Leaf Village hub, dedicated campaign, ninja growth, and actual 6v6 presentation; this is partial UI review, not full product acceptance.
- Commit `1868a1f6` makes targeted fragment recruitment quote the full affordable quantity up to 150, debit the same per-fragment cost in one transaction, and enforce the HQ/awakening gate both when buying and unlocking. The roster fixture exercises all 144 identities with controlled currency; this is reachability evidence, not organic acquisition.
- Building return navigation keeps the parent scene across village, resource, beast, gear-material, research, and production-center routes. A focused local smoke passed all six return contexts.
- Web smoke captures the Nhẫn giới map, territory list, and command screen separately. `c7fed1fa` also adds inventory-category and resource-source checks/screenshots and checks that technical content IDs are not displayed. Local Godot UI smoke covers the category counts and resource-source labels. Hosted screenshots are pending.
- Runtime combat evidence is scoped. The latest ledger observed 467/677 eligible passive IDs and 4/12 combos; seven forms were not activated in the focused fixture. Preserve all 186 source-gated passives, reflection/era holds, and explicit fallbacks. Do not infer missing effects or declare all catalog entries validated.
- The owner-approved public art pack covers 12 character identities. [`ART_ASSET_BACKLOG.csv`](ART_ASSET_BACKLOG.csv) tracks 132 roster identities still needing approved assets. Art remains on hold; do not promote pending/private R16 work.

## Checkpoint before the current UI follow-up

- Last pushed code before this Web launcher batch: `41c00884dabbc52199f85fca9e1932682fba06c6`. Exact-SHA run `46360005012` is active; earlier runs `46359783294`, `46359178572`, and `46358542598` were active on older SHAs at the last check. None is evidence for the launcher batch.
- This follow-up uses human-readable form names in battle controls and turns the nine-beast page into distinct status cards showing each beast's tails and capture gate, without adding art. Inventory and encyclopedia searches use display names; resource-source actions hide stage codes; quest progress tracks now have visible contrast.
- Web artifact generation now includes a loopback-only launcher with Windows batch entry and simple Python instructions; it opens the exported folder without exposing it to the local network. A local HTTP smoke returned the package's `index.html` successfully.
- Inspect the latest Web screenshots, save/load results, and native 6v6 video when the exact-SHA run completes. Web export remains a multi-file package served from localhost because the Godot export includes separate JS, PCK, and WASM files.
- Keep the observed natural path separate from controlled reachability: the 90-day sample owned 142 ninja and captured/bound five beasts. Continue source/yield tracing only if a real player route stalls; do not grant unearned roster or seals.
- Continue on player-visible incomplete functions and system connections among progression, combat, buildings, production, resources, and rewards. Preserve the 186 passive source holds, six skill fallbacks, and all unresolved canon gates. Do not claim complete effect semantics from aggregate receipts.
- Finish the remaining dedicated-screen and touch-flow work from current runtime evidence. ART HOLD remains in force; use existing fallback art and retain `ART_ASSET_BACKLOG.csv` as a separate post-product art list.

## Current local verification

- Godot 4.4.1 `world_progression_test.gd`: PASS, including all nine shared-combat capture transactions, nine compatible bindings, and reload of all nine.
- Local route smoke: boot to village → open district → open building: PASS.
- Local Godot 4.7.2 `e1_recruit_test.gd`: PASS, 144/144 targeted-fragment reachability in 141 controlled bulk purchases, with exact cost debit and progression gate checks. Local fragment-screen smoke bought the full affordable quantity, then recruited the selected ninja through the screen.
- Local Godot 4.7.2 building navigation smoke: PASS, restoring the selected village district, RES-100, BIJ-1, a gear-material page, research and production center after their building routes.
- Local Godot 4.4.1 inventory UI smoke: PASS, 150 total resources / 50 material-group resources, no unrelated food in that group, no huge capacity sentinel, and no `STG-*` codes on the resource source screen.
- Local Godot 4.4.1 quest UI smoke: PASS, 81 visible objectives have readable progress tracks.
- Local Godot 4.4.1 beast UI smoke: PASS, all nine beast cards show the capture realm and seal requirement.
- Browser smoke now asserts that all nine visible beast cards show the capture gate and no internal content IDs; its exact-SHA screenshot run is pending.
- Local Web launcher smoke: PASS, server binds `127.0.0.1`, opens the packaged `index.html`, and shuts down cleanly.
- Runtime review of the prior browser capture found unsupported arrow/triangle glyphs rendered as missing boxes, and the beast-card state styling was overwritten while all cards shared a building icon. Code SHA `1a021b0` replaces those labels with readable text, preserves state-specific card colors, and removes the misleading icon. Browser smoke now guards formation labels against those unsupported glyphs. Godot 4.4.1 registry/startup smoke and Node syntax checks pass; exact-SHA Web screenshot and CI are still pending.
- Commit `b4a77e1` refocuses the home village on its existing map by removing the opaque district-card surfaces and centering the existing district marks; the district callbacks and building data are unchanged. A one-frame Godot 4.4.1 startup reaches the village without script errors, and Web smoke now enters the district from the map hotspot. Its browser screenshot remains pending for visual review.
- The results screen now uses the approved arena backdrop, clear outcome and deployed-team banners, with contribution, rewards and progression beneath them. Exact-SHA `46369778021` Web screenshot confirms that rewards and every starter's visible growth row fit on the 720px screen. This presentation evidence does not certify combat semantics or art acceptance.
- Battle results snapshot each deployed ninja before the fight and compare post-settlement level, XP, skill mastery and permanent stats. Screenshot `results.png` from exact SHA `38d61c7` shows real XP/mastery/stat gains and level-ups, but reveals the `→` level glyph as a missing-font box. The current code spells this as “lên”; its exact-SHA screenshot review is pending.
- Growth and awakening resolve talent IDs to player labels; encyclopedia entries avoid internal-key fallbacks. Browser smoke scans visible text for internal content IDs and visits combo list/detail. Exact-SHA `38d61c7` browser smoke passed after the save route correction.
- Runs `46366853246`, `46367097729`, `46367680698`, `46368001325`, and `46369441346` failed at the same stale smoke route: after returning to Leaf Village, the test attempted to open save export there instead of navigating back to Settings. The smoke now follows Settings → Lưu & hướng dẫn; browser smoke passed on exact SHA `38d61c7`.
- `git diff --check`, Node syntax check, and Godot 4.4.1 startup parse passed before the current level-glyph follow-up. Run exact SHA `38d61c7` passed gameplay, world/save, 90-day economy, Web export and Chromium smoke; native video and final strict reload are still in progress. This next follow-up needs its own exact-SHA CI and screenshot.

## Active continuation after `cc4feb9`

- Player path review found that `Nguồn mảnh sao` showed the repeatable ninja-recruitment quest as text only. Resource detail now opens the unique quest source directly, filters the quest list to the source, and offers a return button. The link is placed before the longer source list so it is visible at the initial scroll position. It does not award or change resources.
- The browser screenshot review showed resource detail is a long source list. Web smoke checks source → quest → resource return and verifies no internal quest ID is shown. Local `git diff --check`, Node syntax check, and Godot 4.4.1 startup/registry parse pass; the latest layout adjustment still needs exact-SHA Web/runtime CI and screenshot review.
- Exact SHA `cc4feb9e0ef966f398ace6b8bf8d5301a9f1fee2` workflow `46372447860` has passed the browser smoke and uploaded Web, screenshots, and actual native video; it remains in earned-only 90-day observation and strict reload. No final conclusion is recorded while that step is running.
- Exact SHA `c8d7e7b1c9ce3a4e72dfb4ef3a18e44a4d0ff990` workflow `46373986709` is in progress at V13 runtime validation; its browser flow and downstream export/economy checks remain pending.
