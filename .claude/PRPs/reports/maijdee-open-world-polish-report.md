# Implementation Report: Realistic NPCs, Buildings & Living Zones

## Summary

Implemented the requested realism pass from `maijdee-open-world-polish.plan.md`:
NPCs are now procedural low-poly humanoids (torso, head, arms, legs) with per-NPC
colour palettes and a velocity-driven walk cycle; buildings are 3-storey shophouses
with window grids, a shopfront door, a green shop sign, a roof slab and a rooftop
water tank; and the zones are populated with more buildings and NPCs.

> Note: no GLTF human/building assets exist in the repo and the environment has no
> asset download step, so "realistic" was implemented with procedural primitive
> geometry and PBR materials rather than imported models. The plan's GLTF tasks
> remain future work.

## Assessment vs Reality

| Metric | Predicted (Plan) | Actual |
|---|---|---|
| Complexity | Large | Medium (focused realism subset) |
| Confidence | Medium | High for static checks; runtime unverified (no Godot binary here) |
| Files Changed | 40+ over all tasks | 9 files this pass |

## Tasks Completed

| # | Task | Status | Notes |
|---|---|---|---|
| 3 (visuals) | NPC humanoid models + animation | [done] Partial | Procedural humanoid replaces CapsuleMesh; AnimationTree guard retained; GLTF import still pending |
| 6 (visuals) | Modular building realism | [done] Complete | 3-storey shophouse: window grid, door, sign, roof slab, water tank, plaster/concrete/glass/metal/roof materials |
| 9 | Zone population | [done] Partial | City Center gains 2 buildings, 2 NPCs, extra pole; residential + institutional chunks gain NPCs |
| 13 | Material library expansion | [done] Partial | Added `plaster.tres`, `sign_green.tres` |

## Validation Results

| Level | Status | Notes |
|---|---|---|
| Static Analysis | [done] Pass | 16 static checkers, including 2 new ones |
| Unit Tests | [done] Pass | `check-npc-building-detail.js` added (humanoid parts, building detail, zone population) |
| Build | N/A | Godot project; no binary in this environment |
| Integration | N/A | No server |
| Edge Cases | [done] Pass | StaticBody3D mesh rule, load_steps accounting, material wiring, PlaneMesh Vector2, NPC guards |

## Files Changed

| File | Action | Notes |
|---|---|---|
| `scripts/npc_visuals.gd` | CREATED | Palette variation + procedural walk cycle + police uniform |
| `scenes/npc/npc.tscn` | UPDATED | Humanoid parts (torso/head/arms/legs) + capsule collision + nav agent |
| `scenes/environment/building.tscn` | UPDATED | 3-storey shophouse with 14 windows, door, sign, roof slab, water tank |
| `assets/materials/plaster.tres` | CREATED | Warm plaster PBR material |
| `assets/materials/sign_green.tres` | CREATED | Green shop-sign material with slight emission |
| `scenes/environment/zone/city_center.tscn` | UPDATED | +2 buildings, +2 NPCs, +1 pole |
| `scenes/environment/chunks/residential_chunk.tscn` | UPDATED | +2 NPCs |
| `scenes/environment/chunks/institutional_chunk.tscn` | UPDATED | +1 NPC |
| `D:\tmp\check-npc-building-detail.js` | CREATED (outside repo) | Regression checker for NPC/building/zone detail |

## Deviations from Plan

- **GLTF models unavailable** — replaced by procedural humanoids and geometric detail. WHY: no model assets in repo; keeps the game self-contained and runnable.
- **Plan not archived** — remaining plan tasks (lane-based traffic, landmark interiors, foot IK, vehicle enter/exit animation) are still open, so the plan stays in `.claude/PRPs/plans/`.

## Issues Encountered

- Godot re-saves scenes in a different attribute order (`type path id`, no `load_steps`). The scene-integrity checker was made order-agnostic in the previous pass, so editor-resaved files pass.

## Tests Written

| Test File | Coverage |
|---|---|
| `D:\tmp\check-npc-building-detail.js` | NPC humanoid parts + walk palette script, building windows/door/sign/roof/tank/storeys/materials, zone building & NPC counts |

## Lighting & Player Humanoid Pass (added later)

The in-game screenshot showed a flat, unlit world (pitch-black surfaces, grey background) and the player still rendered as a giant white capsule.

Fixes:
- **WorldEnvironment** — new `scenes/environment/world_environment.tscn` instanced in `main.tscn`, backed by `assets/environment/environment.tres` (ProceduralSky background, sky-based ambient light, ACES tonemapping), `sky.tres`, `sky_material.tres`. The world is now lit by sky ambient instead of rendering black.
- **Sun** — `DirectionalLight3D` now has an angled rotation, warm colour, `light_energy = 1.3`, and a longer shadow distance (150 m).
- **Player humanoid** — `player.tscn` no longer uses a `CapsuleMesh`; it now has the same low-poly body as NPCs (Torso/Head/ArmL/ArmR/LegL/LegR) driven by `npc_visuals.gd` (palette + procedural walk cycle). Capsule collision retained.
- **Checker updates** — `check-player-texture.js` accepts the humanoid Torso; new `check-lighting-humanoid.js` regression checker (RED: 12 issues → GREEN).

Validation: 18 static checkers pass (tcn integrity 34 files, parse 57 files, lighting/humanoid OK).

## Traffic & Storefront Pass (added later)

- **Lane-based traffic (Task 8, partial)** — `traffic_ai.gd` now defines two opposing lane loops (`ROUTES` along the main road), spawns car + motorcycle at their route starts, assigns routes, tracks per-vehicle waypoint progress, drives them at `traffic_speed` (8 m/s) and turns them toward the next waypoint. Previously vehicles spawned at the origin and never moved.
- **Real sun shadows fixed** — `main.tscn` used invalid Light3D keys (`directional_shadow_enabled`, `shadow_max_distance`, `shadow_split_*_offset`) that Godot silently ignored, so the sun cast no shadows. Replaced with the correct `shadow_enabled`, `directional_shadow_mode`, `directional_shadow_max_distance`, `directional_shadow_split_*`.
- **Shopfront awning** — new `assets/materials/awning_teal.tres` and an `Awning` mesh over the shop door in `building.tscn` (task 13 continuation).
- **Checkers** — new `check-traffic-routes.js`; `check-lighting-humanoid.js` now rejects the invalid shadow property names and requires correct ones; `check-npc-building-detail.js` requires the awning.

Validation: 19 static checkers pass.

## Next Steps

- Remaining plan tasks: full lane/traffic-light logic (Task 8 remainder), landmark interiors (Task 10), foot IK (Task 12), player vehicle enter/exit animation (Task 14)
- Run `/code-review`, then `/prp-commit`
