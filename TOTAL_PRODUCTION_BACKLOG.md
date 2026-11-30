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
- Player-facing UI changes now committed at `b255c9de` (Leaf Village center and interactive building entrances), `24ec4f18` (ninja growth screens centered on the selected character), and `78be1bc3` (single-pull character reveal). Visual review and exact-SHA CI for those changes are still pending; runs `46352596205` and `46354291434` were queued at the last check.
- Commit `1868a1f6` makes targeted fragment recruitment quote the full affordable quantity up to 150, debit the same per-fragment cost in one transaction, and enforce the HQ/awakening gate both when buying and unlocking. The roster fixture exercises all 144 identities with controlled currency; this is reachability evidence, not organic acquisition.
- Building return navigation keeps the parent scene across village, resource, beast, gear-material, research, and production-center routes. The screen ID mismatch on resource detail is fixed; a focused local smoke passed all six return contexts. These changes still need exact-SHA CI and screenshots.
- Web smoke now captures the Nhẫn giới map, territory list, and command screen as separate runtime screenshots; `node --check tests/web-smoke.cjs` passes. The screenshots await the latest hosted run.
- Runtime combat evidence is scoped. The latest ledger observed 467/677 eligible passive IDs and 4/12 combos; seven forms were not activated in the focused fixture. Preserve all 186 source-gated passives, reflection/era holds, and explicit fallbacks. Do not infer missing effects or declare all catalog entries validated.
- The owner-approved public art pack covers 12 character identities. [`ART_ASSET_BACKLOG.csv`](ART_ASSET_BACKLOG.csv) tracks 132 roster identities still needing approved assets. Art remains on hold; do not promote pending/private R16 work.

## Continue next

1. Commit and push the building return-navigation follow-up. Run `godot-smoke.yml` on that exact branch SHA, then inspect its updated Web screenshots and native video before calling the UI complete.
2. Keep the natural 90-day observations separate from controlled reachability: the prior sample owned 142 ninja and captured/bound five beasts. Continue tracing endgame resource yield if a real player route stalls; do not grant unearned roster or seals in the actual game.
3. Address remaining player-visible incomplete functions and connections among progression, combat, buildings, production, resources, and rewards. Keep One Game and existing services authoritative.
4. Improve eligible passive/combo/form mechanics by confirmed contract and actual runtime effect. Do not test every skill repeatedly, change tests to force PASS, clear source holds, or claim full semantics from aggregate receipts.
5. Finish dedicated-screen layout and touch flow where current captures show clipped primary actions or dashboard-like presentation. Use fallback art; no AI asset production is requested.
6. Keep Save/Load and Web offline-package checks on the changed exact SHA. Current Web export is self-contained as a folder, not a single-file build.

## Current local verification

- Godot 4.4.1 `world_progression_test.gd`: PASS, including all nine shared-combat capture transactions, nine compatible bindings, and reload of all nine.
- Local route smoke: boot to village → open district → open building: PASS.
- Local Godot 4.7.2 `e1_recruit_test.gd`: PASS, 144/144 targeted-fragment reachability in 141 controlled bulk purchases, with exact cost debit and progression gate checks. Local fragment-screen smoke bought the full affordable quantity, then recruited the selected ninja through the screen.
- Local Godot 4.7.2 building navigation smoke: PASS, restoring the selected village district, RES-100, BIJ-1, a gear-material page, research and production center after their building routes.
- `git diff --check`: PASS. These local checks do not replace the pending exact-SHA CI or visual review.
