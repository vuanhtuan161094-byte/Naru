# M01-R8 — Premium Pixel VFX pilot

Status: implementation candidate, visual acceptance OPEN.

## Existing asset routing audit (code-level)
- FAST factory covers 1,152 skills / 146 families by shared source routing; routes are presentation-only and optional external assets may not be present in the standard public build.
- Existing premium anime flipbooks are not necessarily pixel art. Keep approved per-skill and shared art for non-pilot routes; no destructive asset replacement.
- Existing rasengan family mixes 12 ordinary/cooperative/variant skills; 3 giant and 3 shuriken routes are separate. Only NIN-001-S5 is overridden in this pilot.
- Element review order: FX-FIRE (flame layers), FX-WATER (fluid + splash), FX-LIGHTNING (branching arcs), FX-WIND (cutting airflow), FX-EARTH (rock and dust). Special groups: FX-RASENGAN, FX-CHAKRA, FX-SPACE, FX-SUSANOO, FX-CLONE, FX-MIND, FX-SUPPORT, FX-TOXIC. Keep individual weapon/projectile/animal/other routes until checked.
- Existing element data is not modified. No assumption all signatures share a color or motion.

## Pilot
- Original deterministic indexed-raster sprite atlas: 640x256, 64px cells, 10 frames per phase, 40 total. Source generator: art/vfx/rasengan_pixel_r8.cjs.
- Four rows: charge, travel, impact, residual. Charge from actual pending cast clock; impact from real contact or deduplicated confirmed damage; travel only if a real projectile exists. No fake projectile for melee.
- Impact and residual use 2x nearest expansion; 1x draw sizes and snapped pixel anchors preserve existing character render path. No change to character, animation, map, HP, CP, skill timings, stats, PvE or combat logic.
- Current charge hand placement is a facing-based approximation, not an authored hand socket. Travel source is right-facing; if a projectile is actually used in later routes, direction-aware art must be verified.
- Inspect the exact-SHA normal-speed Godot video and look for NARU_R8_RASENGAN_DRAW phase logs before claiming runtime visual success. No broad rollout until pilot quality is accepted; pixel atlas inspection does not count as gameplay approval.

## Next gate
Accept or revise NIN-001-S5 at x1. Then extend only approved family templates and separate unique signatures (giant Rasengan, Rasenshuriken, Chidori, fire dragon, water dragon, Susanoo, etc.). Do not overwrite source assets. Keep ONE GAME and existing character art.
