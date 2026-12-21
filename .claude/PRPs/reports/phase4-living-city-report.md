# Implementation Report: Phase 4 — Living City

## Summary

Implemented the Phase 4 Living City systems for MAIJDÉE: OPEN WORLD: pedestrian AI with the plan's state machine (Idle → Walking → Working → Talking → Investigating → Fleeing → Fighting → Returning), traffic AI that drives car and motorcycle instances along waypoint routes, NPC daily routines driven by the WorldTime day/night cycle, shop interactions (shopkeepers respond to the interact action), police patrols along predefined waypoint loops, and timer-driven random encounters/events. The existing WorldTime day/night cycle is integrated: NPCs return home at night and streetlights activate via the existing WorldTime system. All existing `.tscn` structure checks still pass.

## Assessment vs Reality

| Metric | Predicted (Plan) | Actual |
|--------|-----------------|--------|
| Pedestrian AI (state machine) | Idle → Walking → Working → Talking → Investigating → Fleeing → Fighting → Returning | Implemented in `scripts/npc_base.gd` (enum + transition helpers) and `scripts/pedestrian_ai.gd` (locomotion + interact/flee/fight transitions) |
| Traffic AI | Vehicles follow routes | `scripts/traffic_ai.gd` spawns car/motorcycle and follows assigned waypoint routes |
| NPC daily routines | Time-dependent activities | `scripts/npc_data.gd` sample data + `scripts/npc_routines.gd` scheduler (work/return based on WorldTime hour) |
| Shop interactions | Talk with shopkeepers | `scripts/shop_interaction.gd` registers shopkeepers; interact sets TALKING state |
| Day/night cycle | Sunrise/sunset/night, streetlights, time-dependent NPC/traffic activity | WorldTime reused; NPC scheduler returns NPCs home at night; `NpcBase.is_night()` helper added |
| Police patrols | Patrol routes | `scripts/police_patrol.gd` + patrol routes in sample data |
| Random encounters/events | Lost wallet, robbery, accidents | `scripts/random_encounter.gd` (timer-driven: lost wallet, robbery, traffic accident, CNG breakdown) |
| Files Changed | — | 8 new scripts + `scripts/main.gd` modified |

## Tasks Completed

| # | Task | Status | Notes |
|---|------|--------|-------|
| 1 | Pedestrian AI (state machine) | [done] Complete | `scripts/npc_base.gd` (NpcState enum + transition helpers), `scripts/pedestrian_ai.gd` (WALKING/RETURNING locomotion, interact/flee/fight) |
| 2 | Traffic AI | [done] Complete | `scripts/traffic_ai.gd`; spawns car + motorcycle, `assign_route`/`update_vehicle` waypoint following |
| 3 | NPC daily routines | [done] Complete | `scripts/npc_data.gd` (sample dataset), `scripts/npc_routines.gd` (schedule by WorldTime hour) |
| 4 | Shop interactions | [done] Complete | `scripts/shop_interaction.gd`; shopkeepers registered, interact sets TALKING |
| 5 | Day/night cycle integration | [done] Complete | `NpcBase.is_night()`, scheduler returns NPCs home outside 06:00–18:00 |
| 6 | Police patrols | [done] Complete | `scripts/police_patrol.gd`; patrol routes from sample data assigned via `assign_route` |
| 7 | Random encounters/events | [done] Complete | `scripts/random_encounter.gd`; 4 event types on a timer |
| 8 | Main scene wiring | [done] Complete | `scripts/main.gd` instantiates NpcRoutineScheduler, TrafficAI, ShopInteraction, PolicePatrol, RandomEncounter |

## Validation Results

| Level | Status | Notes |
|-------|--------|-------|
| Static Analysis | [done] Pass | `node /tmp/check-gdscript.js` (file presence, required markers, tab indentation, bracket balance, no console.log) → GDSCRIPT CHECKS OK; `node /tmp/check-scenes.js` → ALL SCENE FILES OK; `node /tmp/check-refs.js` → ALL REFS OK |
| Unit Tests | N/A | No GDScript test framework configured (Godot headless unavailable in this environment) |
| Build | N/A | Export/run requires the Godot 4.8 editor (binary not launchable from the sandbox) |
| Integration | [done] Pass (static) | `scripts/main.gd` instantiates all Phase 4 systems; preload paths in `scripts/traffic_ai.gd` (car.tscn, motorcycle.tscn) resolve; node path lookups (`/root/Main/WorldTime`, `/root/Main/PolicePatrol`, `/root/Main/ShopInteraction`) match node names set in main.gd |
| Edge Cases | [done] Pass (static) | State machine enum covers all plan states; `set_state` ignores transitions while dead; duplicate shopkeeper registration prevented; patrol route wrap-around via modulo |

**Note:** Runtime validation in the Godot 4.8 editor could not be executed in this environment (the Godot binary could not be launched from the sandbox). Static validation was performed with local scripts instead.

## Files Changed

### New files
| File | Action |
|------|--------|
| `scripts/npc_base.gd` | CREATED — NpcBase (CharacterBody3D) with NpcState enum, transition helpers, is_night() |
| `scripts/pedestrian_ai.gd` | CREATED — PedestrianAI: WALKING/RETURNING locomotion, interact/flee/fight transitions |
| `scripts/traffic_ai.gd` | CREATED — TrafficAI: spawns car/motorcycle, assign_route, update_vehicle waypoint following |
| `scripts/npc_data.gd` | CREATED — sample NPC dataset + create_instance factory |
| `scripts/npc_routines.gd` | CREATED — NpcRoutineScheduler: spawns NPCs, schedules routines from WorldTime hour |
| `scripts/shop_interaction.gd` | CREATED — ShopInteraction: shopkeeper registration, interact handling |
| `scripts/police_patrol.gd` | CREATED — PolicePatrol: collects police, assign_route, patrol movement |
| `scripts/random_encounter.gd` | CREATED — RandomEncounter: timer-driven random events |

### Modified files
| File | Action |
|------|--------|
| `scripts/main.gd` | UPDATED — instantiates NpcRoutineScheduler, TrafficAI, ShopInteraction, PolicePatrol, RandomEncounter |
| `.claude/PROGRESS.md` | UPDATED — Phase 4 task table |
| `.claude/PRPs/reports/phase4-living-city-report.md` | CREATED — this report |

## Deviations from Plan

1. **Plan archive skipped** — The master plan (`.claude/plans/maijdee-open-world.plan.md`) contains Phases 4–7 specifications; the master plan is kept (same deviation as Phase 3).
2. **Police units are PedestrianAI instances** — Sample police data is instanced as PedestrianAI nodes; the PolicePatrol manager assigns and follows their patrol routes. This keeps a single NPC base class instead of a separate police scene/script.
3. **No GDScript unit tests** — No GDScript test framework is configured; validation is static (structural scripts).

## Issues Encountered

- `scripts/main.gd` uses CRLF line endings; edits must preserve `\r\n` (handled when patching).
- The Godot binary could not be executed in this environment, so scene/resource parse errors cannot be checked at runtime; format conformance was enforced by the static `.tscn` checkers (unchanged by this phase).

## Tests Written

None — no GDScript test framework is configured.

## Next Steps

- [ ] Open the project in the Godot 4.8 editor and validate runtime (scene load, NPC state machine, traffic routes, patrols, random encounters)
- [ ] Run `/code-review` on the new GDScript files
- [ ] Create PR via `/prp-pr` when ready
- [ ] Phase 5: Action Gameplay
