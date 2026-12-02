# Naru VFX Studio v2 — port of Tu Tiên Nhàn Rỗi
Exact upstream core (studio.py, bake.mjs, batch.py) copied from vuanhtuan161094-byte/tutiennhandoi@a360a775c34cee6c90fbb73d7187bd0b66767b3e, CI 46778225555. Naru-specific presets and adapter only. Source recipe engine pinned to patch-gg/pixelfx@5294518ce7c72e48b6100a744596e0acf57f2826. The engine rasterizes seeded recipes into alpha sprites at build time, no source renderer in shipped Godot game.

Run from repository root:
```sh
python tools/game-production/vfx-studio/studio.py check-presets
python tools/game-production/vfx-studio/batch.py plan --batch tools/game-production/vfx-studio/batches/lightning-production.json
git clone https://github.com/patch-gg/pixelfx.git /tmp/naru-pixelfx
git -C /tmp/naru-pixelfx checkout --detach 5294518ce7c72e48b6100a744596e0acf57f2826
python tools/game-production/vfx-studio/build_naru_pack.py --source /tmp/naru-pixelfx --cache /tmp/naru-vfx-cache
```

Three presets share the same validated cache. No actor image is baked: charge uses empty actor mask. Runtime adapter retains exact source pivots, FPS, peak, atlas hashes. CI renders real existing character art in the controlled per-skill review and gameplay separately. R4 homemade dragon is held: no credible dragon master in source engine. Kirin currently uses storm and vertical strike, NOT finished canon silhouette. Add a separately approved transparent dragon master through a future studio asset recipe; don't substitute poster crops. No VFX01 changes, no actor redesign, no combat engine changes. Source license preserved in evidence. Technical pass is not owner art approval.

## V4 Naru authoring extension
Read RESEARCH_V4.md. Native ink render mode preserves original pixel colors and restricts light-only halo; existing grade mode remains available. `choreography/lightning.json` defines separate cast/release/contact/travel tracks, frames, anchors, scale, and timing. `visual_timeline.py` compiles this against actual skill definitions and atlas metadata; emits `visual-audit.json` with per-frame silhouette/coverage/bright-core diagnostics. Runtime consumes the compiled tracks, not per-skill drawing code. Warnings require visual review. No imported rig or new actor motion. Source dragon master is still HOLD.

## V5 premium authoring
`masters/master-spec.json` ingests native transparent master PNG or an explicitly labeled source keypose with exact hashes and pivots. `master_authoring.py` compiles masters, frame-bound manual anchors and review sheets. Three candidate masters; Kirin is a single raster head animated by choreography (not frame-by-frame dragon art). Existing actor strips are untouched. Seven manually marked Cast/Attack strips (42 cells requested); exact path + hash + displayed frame are required, otherwise runtime logs estimate. Release attack pose only when existing authored clip and engine release allow it. `anchor-report.json`, `master-index.json`, visual-audit and exact-SHA videos are review evidence. No automatic art acceptance. Missing directions and unmarked variants remain HOLD. Generic manifest usable as a contract for other projects; not yet integrated in them.
