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

## Parse Error Fixes (Godot 4.8 parse output)

Fixes applied for the Godot 4.8 parse errors reported after Phase 4:

| # | Error | Fix |
|---|-------|-----|
| 1 | `Member "velocity" redefined (original in native class 'CharacterBody3D')` (`scripts/player_controller.gd`) | Removed the `var velocity` redeclaration; `velocity` is now used as the native `CharacterBody3D.velocity` property |
| 2 | `Function "callable()" not found` (`scripts/player_controller.gd`) | Replaced Godot 3 `callable(...)` with Godot 4 `Callable(...)`; the bogus signal `connect()` calls (InputHandler defines no signals) were removed and replaced with polling via `input_handler.is_action_just_pressed(...)` |
| 3 | `Could not find type "SkyMaterial"` (`scripts/world_time.gd`) | `sky_material` is now untyped (`@export var sky_material = null`) |
| 4 | `Identifier "rendering_environment_ambient_light_color" not declared` (`scripts/world_time.gd`) | Removed the invalid ambient-light assignment block |
| 5 | `Cannot call non-static function "create_instance()" on the class "NpcData"` (`scripts/npc_routines.gd`) | `NpcData.create_instance` is now `static func create_instance(data: Dictionary) -> Node` |
| 6 | `Member "engine_force" redefined` / `Member "steering" redefined` (`scripts/vehicle_controller.gd`) | Removed the `var engine_force` / `var steering` redeclarations; both are native `VehicleBody3D` properties |
| 7 | `get_wheel_count()` / `set_wheel_torque()` / `set_wheel_brake()` / `set_wheel_steer()` not found (`scripts/vehicle_controller.gd`) | Removed the invalid wheel API calls (native `engine_force` / `steering` are driven directly by the existing lerp logic) |
| 8 | `The method "set_position()" overrides a method from native class "Node3D"` (`scripts/npc_base.gd`) | Renamed to `set_global_position()` (no override) and added `set_waypoint()` on `NpcBase` |
| 9 | `The scene unique ID must contain only letters, numbers, and underscores` (all `.tscn` with `[sub_resource]` tags) | `[sub_resource]` ids changed from `uid://...` to identifier-safe ids (e.g. `uid://building-mesh` → `building_mesh`), with matching `SubResource("...")` references updated |

Additional GDScript validity fixes applied while repairing the Phase 4 scripts:

- `scripts/input_handler.gd`: `input.y -= 1.0` style Vector2 component mutations replaced with full-vector assignments (`input = input + Vector2(...)`).
- `scripts/player_controller.gd`: `velocity.x/y/z = ...`, `cam_forward.y = 0`, `cam_right.y = 0` replaced with full `Vector3` assignments.
- `scripts/pedestrian_ai.gd`: `velocity.x/z/y = ...` replaced with a single `velocity = Vector3(...)` assignment.
- `scripts/traffic_ai.gd`: `update_vehicle()` node cast corrected to `VehicleBody3D` (for `linear_velocity`).
- `scripts/shop_interaction.gd`: player node cast corrected to `Node3D`.
- `scripts/npc_base.gd`: `is_night()` now casts the WorldTime node before calling `get_time_of_day()`.
- `scripts/npc_routines.gd`: WorldTime lookup cast to `WorldTime`.
- `scripts/npc_data.gd`: police `patrol_route` data flattened (was double-nested `[[Vector3, ...]]`).
- `scripts/main.gd`: Phase 4 system creation order fixed — `PolicePatrol`, `ShopInteraction`, then `NpcRoutineScheduler` (so NPC spawning finds the patrol/shop roots).
- `scripts/traffic_ai.gd`: added `_process(delta)` so `update()` is no longer dead code.
- `scripts/police_patrol.gd`: `update()` skips NPCs that are not `NpcBase` or not alive.

## Follow-up Parse Errors (runtime Godot 4.8 output)

Additional parse/load errors surfaced when the project was run, fixed:

| # | Error | Fix |
|---|-------|-----|
| 1 | `Parse Error: Expected 3 arguments for constructor` (`scenes/environment/road_network/road_straight.tscn:4`, `road_straight.tscn:12`, `road_curve.tscn:4`, `road_intersection.tscn:4`) | Two-argument `Vector3(a, b)` calls (invalid: `Vector3` needs x, y, z) changed to three arguments with third component `0` |
| 2 | `Required virtual method Texture2D::_get_height/_get_width must be overridden` (`scenes/player/player.tscn`) | Removed the abstract `Texture2D` sub_resource and its `texture = SubResource(...)` reference |
| 3 | `AudioStream` sub_resource in `scenes/player/player.tscn` (abstract class, same instantiation failure class) | Removed the abstract `AudioStream` sub_resource and its `stream = SubResource(...)` reference; `load_steps` adjusted (4 -> 2) |
| 4 | `The method "set_global_position()" overrides a method from native class "Node3D"` (`scripts/npc_base.gd:89`) | Removed the custom `set_global_position()` (Node3D already provides it); the caller in `scripts/npc_routines.gd` now assigns `base_npc.global_position` directly |

The `Parse error` messages at `scenes/environment/zone/city_center.tscn:21`, `scenes/environment/zone/open_world.tscn:13`, `scenes/environment/zone/outskirts.tscn:11`, and `scenes/main.tscn:42` were cascades of the road_network scene failures (those node lines `instance=ExtResource(...)` the road scenes), so they resolve once the road scenes parse.

Validation: new checker `/tmp/check-godot-parse.js` (RED: 6 problems; GREEN: OK over all `.tscn`/`.gd` files), plus the existing checkers (`check-gdscript.js`, `check-scenes.js`, `check-refs.js`) and a `.tscn` SubResource/ExtResource reference consistency check.

## Follow-up 2: Runtime load errors (material remap, class lookup, parent paths)

Errors surfaced on the next run:

| # | Error | Fix |
|---|-------|-----|
| 1 | `WARNING: Godot 3.x SpatialMaterial remapped parameter not found: use_specular_ambient_occlusion` (8 `assets/materials/*.tres` + `scenes/environment/road_network/road_straight.tscn`) | Removed the `use_specular_ambient_occlusion` lines (parameter does not exist in Godot 4 StandardMaterial3D) |
| 2 | `ERROR: Cannot get class 'InputHandler'/'WorldTime'/'LODManager'/'EnvironmentStreaming'` | In `scenes/main.tscn`, the node headers no longer reference the global class names as `type=`; they now use `type="Node"` with the script attached via `script = ExtResource(...)` (the global class cache was missing) |
| 3 | `WARNING: Parent path './StreetEnvironment/StaticBody3D_Ground' for node 'CollisionShape3D' has vanished` (`scenes/environment/street.tscn`) | Corrected `parent="StreetEnvironment/StaticBody3D_Ground"` to `parent="StaticBody3D_Ground"` |
| 4 | `WARNING: Parent path './Chowrasta/CenterPlaza' for node 'CollisionShape3D' has vanished` (`scenes/environment/landmarks/chowrasta.tscn`) | Corrected `parent="Chowrasta/CenterPlaza"` to `parent="CenterPlaza"` |

## Follow-up 3: Input key handling and glass material properties

Errors surfaced on the next run:

| # | Error | Fix |
|---|-------|-----|
| 1 | `SCRIPT ERROR: Invalid type in function 'is_key_pressed' in base 'Input'. Cannot convert argument 1 from String to int.` (`scripts/input_handler.gd:72` and `:116`) | Added `KEY_NAME_TO_CODE` mapping (e.g. `"w" -> KEY_W`) and an `_is_input_pressed_by_name()` helper; both call sites now use it instead of passing the String directly |
| 2 | `WARNING: Godot 3.x SpatialMaterial remapped parameter not found: transparency_alpha_use_alpha` / `depth_draw_alpha` (`assets/materials/glass.tres`) | Removed the `transparency_alpha_use_alpha = true` and `depth_draw_alpha = 1` lines |

Validation: new checker `/tmp/check-input-fix.js` (RED: 5 problems; GREEN: OK), plus all existing checkers (`check-godot-parse.js`, `check-gdscript.js`, `check-scenes.js`, `check-refs.js`, `check_tscn_refs.js`).

Row 1 fix also covers mouse buttons: `mouse_left`/`mouse_right` (used by the `fire`/`aim` actions) are now handled via `MOUSE_NAME_TO_BUTTON` + `Input.is_mouse_button_pressed()`, so no key in `INPUT_MAP` is passed as a String to `Input.is_key_pressed`.

## Follow-up 4: ShopInteraction used the global Input API

Runtime output:

```
[0] _process (res://scripts/shop_interaction.gd:11)
ERROR: The InputMap action "interact" doesn't exist.
```

Errors repeated every frame because `Input.is_action_just_pressed("interact")` is called on an action that is never registered in the InputMap (the project's input actions are managed by the `InputHandler` helpers, not by the InputMap singleton).

| # | Error | Fix |
|---|-------|-----|
| 1 | `ERROR: The InputMap action "interact" doesn't exist.` (`scripts/shop_interaction.gd:11`) | `shop_interaction.gd` now gets the `InputHandler` via `get_node("/root/InputHandler")` (same pattern as `player_controller.gd`) and uses `input_handler.is_action_just_pressed("interact")` |

Validation: new checker `/tmp/check-inputmap.js` (RED: shop_interaction.gd flagged; GREEN: OK), plus all existing checkers (`check-godot-parse.js`, `check-input-fix.js`, `check-gdscript.js`, `check-scenes.js`, `check-refs.js`, `check_tscn_refs.js`).

## Follow-up 5: ShopInteraction path lookup and chunk positioning

Runtime output (after the InputMap fix):

```
ERROR: Node not found: "/root/InputHandler" (absolute path attempted from "/root/Main/@Node@7).
  at: (scene/main/node.cpp:1990)
   at: _ready (res://scripts/shop_interaction.gd:12)
```

`shop_interaction.gd` was changed to `get_node("../InputHandler")` because ShopInteraction is a child of Main (like the other system nodes), so the relative path resolves to Main/InputHandler.

Also, `environment_streaming_enhanced.gd:_load_chunk` set `chunk_instance.global_position = origin` before `add_child(chunk_instance)`, which triggered `Condition "!is_inside_tree()" is true. Returning: Transform3D()`. The assignment now happens after `add_child`.

Validation: all existing checkers still pass (`check-godot-parse.js`, `check-input-fix.js`, `check-gdscript.js`, `check-scenes.js`, `check-refs.js`, `check_tscn_refs.js`, plus the new `check-inputmap.js`).

## Follow-up 6: Placeholder mesh dimensions

The game window showed only tiny white specks because the placeholder `BoxMesh`/`PlaneMesh` sub-resources had no `size`, so they rendered at Godot's default size (1×1×1).

Fix: added `size = Vector3(4, 3, 2)` to every `BoxMesh` sub-resource and `size = Vector3(8, 20, 0)` to the `PlaneMesh` sub-resources that lacked one (files under `scenes/environment/`, `scenes/environment/landmarks/`, `scenes/environment/pieces/`, `scenes/environment/urban_assets/`, `scenes/vehicle/`).

Remaining known gap: the player's `Sprite3D` still has no texture (no texture assets exist in the repo), so the player remains invisible.

## Follow-up 7: Street ground mesh, player sprite texture, chowrasta plaza mesh

The street ground, chowrasta plaza, and player were still invisible.

Fix:
- `scenes/environment/street.tscn`: added a `PlaneMesh` sub-resource (`ground_mesh`, `size = Vector3(8, 20, 0)`) and a `MeshInstance3D` node (`GroundMesh`) under `StaticBody3D_Ground`.
- `scenes/environment/landmarks/chowrasta.tscn`: added a `PlaneMesh` sub-resource (`plaza_mesh`, `size = Vector3(8, 20, 0)`) and a `MeshInstance3D` node (`PlazaMesh`) under `CenterPlaza`.
- `scenes/player/player.tscn` + new `scripts/player_sprite.gd`: attached a script to the `Sprite3D` node that creates a procedural `ImageTexture` (flat placeholder color) and assigns it to `texture`, so the player is visible. No texture image assets exist in the repo.

Validation: new checkers `check-street-ground.js`, `check-player-texture.js`, `check-static-body-mesh.js` (RED before the fix, GREEN after); all existing checkers still pass.
