# Naru FINAL kit — quick start
Baseline inspected product/total-game-completion 74433dd274e68fe6e17a53f6d673c8df68c32775 (E1-E4 product), integration/one-game cb6a2b3cff64a8ca694f825f51ccef8b4d8da96e (separate art baseline). Existing AGENTS and live design branch remain authority. No gameplay edits or integration approval in this kit. Use skill naru-luna-final only if owner authorizes the agent and scope; direct ChatGPT policy otherwise stays.
## Commands (repo root; Node 18+ standard library)
    node tools/luna/final/naru.mjs selftest
    node tools/luna/final/naru.mjs audit
    node tools/luna/final/naru.mjs lookup NIN-001-S5 12
    node tools/luna/final/naru.mjs symbols ultimate 20
    node tools/luna/final/naru.mjs graph game/main.gd
    node tools/luna/final/naru.mjs knowledge "dot pha" 12
    node tools/luna/final/naru.mjs assets NIN-001 30
    node tools/luna/final/naru.mjs ci godot 10
    node tools/luna/final/naru.mjs web /path/to/export
    node tools/luna/final/naru.mjs evidence /path/to/captures
    node tools/luna/final/naru.mjs benchmark A.json B.json
Lookup reads local JSON and emits bounded record excerpts; first hits only, exact keys not complete references. Graph is literal res://, no call graph. Asset inventory is not approval. Node CLI not executed in full checkout here; pure helper tests executed in JS isolate and actual data audit recorded in BASELINE_AUDIT.json. Run selftest then audit in actual checkout before relying on CLI. Optional visual tool (Pillow): `python tools/luna/final/naru_visual.py selftest`, `python tools/luna/final/naru_visual.py atlas STRIP.png`, `python tools/luna/final/naru_visual.py compare BEFORE.png AFTER.png --output /tmp/review.png`. Synthetic local test PASS; manual visual judgment still mandatory. 
## Read by scope
ARCHITECTURE.md: file/branch ownership, source precedence and routes. COMBAT.md: engine, power, 6v6 and tests. WORLD.md: earned-only journey, save and economy. ART_UI.md: source intake, village, real combat and navigation. SOURCE_RESEARCH.md: external reference evidence and methods. JOURNEYS.csv: acceptance, not checklist progress. HANDOFF.md: one prompt. BENCHMARK.json: actual comparable runs only. Preserve current QA and release gates.

## Final re-audit
Read docs/luna-final/FINAL_REVIEW.md before planning product or art work. ART_READINESS_SNAPSHOT.json records selected R16 candidates; use naru_art_readiness.mjs --selftest and <local-art-ref> for read-only reconciliation. Reuse existing factory tooling on art branch; no duplicate packer, no automatic integration or approval. Profile actual bottlenecks before optimizing and use exact-SHA evidence.
