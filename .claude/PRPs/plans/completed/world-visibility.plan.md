# Plan: Make Buildings, Roads, NPCs, and Player Visible in the Running Game

## Summary

The project runs (Godot 4.8, main scene `res://scenes/main.tscn`), but the world does not visibly show roads, the street ground, buildings, landmarks, NPCs, or a movable player. Static analysis of the Godot 4 text scene format found concrete defects:

1. Every `PlaneMesh` sub-resource in the repo is written with `size = Vector3(...)`, but `PlaneMesh.size` is a **Vector2** in Godot 4, so the scene text loader rejects those sub-resources. Roads, the street ground, the Chowrasta plaza, and the window glass therefore never load.
2. Many `BoxShape3D` (and the player `CapsuleShape3D`) sub-resources have no size properties at all, so collision shapes are degenerate.
3. `scripts/player_controller.gd` is not attached to the `Player` node in `scenes/player/player.tscn`, so the player cannot move.
4. No NPC scene exists; `scripts/pedestrian_ai.gd` / `scripts/npc_base.gd` exist but are never instanced in any zone scene.
5. `scripts/main.gd` re-creates `InputHandler` and `WorldTime` nodes although `scenes/main.tscn` already defines them (duplicate nodes).

This plan fixes each so the existing scene assets (roads, ground, buildings, landmarks, player, NPCs) become visible and the player can move.

## User Story

As a game developer working on the MAIJDÉE prototype,
I want the existing scene assets (roads, ground, buildings, landmarks, player, NPCs) to load and be visible, and the player to respond to input,
so that the game can be explored by pressing Play (F5) in the Godot editor.

## Problem → Solution

**Current state:** Godot rejects the `PlaneMesh` sub-resources (Vector3 size), collision shapes are empty, the player node has no `PlayerController` script, no NPC scene/instances exist, and `main.gd` duplicates `InputHandler`/`WorldTime`.

**Desired state:** All `PlaneMesh` sub-resources use `Vector2` sizes; all `BoxShape3D`/`CapsuleShape3D` sub-resources have extents; the player node has the `PlayerController` script; a minimal NPC scene exists and is instanced in zone scenes; no duplicate `InputHandler`/`WorldTime` nodes.

## Metadata

- **Complexity**: Medium (about 20 `.tscn` files, 1 new `.tscn`, edits to `scripts/main.gd`, 1 new external checker)
- **Source PRD**: `.claude/PRPs/plans/completed/maijdee-open-world.plan.md`
- **PRD Phase**: Phase 1 (visual prototype) / Phase 4 (living-city NPC systems)
- **Estimated files**: 20 `.tscn` + 1 new `.tscn` (NPC) + `scripts/main.gd` + 1 new checker in `D:\tmp`

---

## UX Design

### Before

```
[scene load failures]        [no player script]      [no NPC scene]
PlaneMesh sub-resources  -->  Player is static    NPCs do not exist
rejected (Vector3 size)      (no movement)        (nothing to see)
        |                        |
        +--> game window with no roads/ground/buildings/NPCs/player movement
```

### After

```
[all PlaneMesh size = Vector2]  [all shape sub_resources sized]
Roads, street ground, plaza,    [Player node has PlayerController
window glass render              script -> player moves with WASD]
[one minimal NPC scene,         [NPCs visible in zone scenes
instanced in city_center and      (PedestrianAI attached)
outskirts]
```

### Interaction Changes

| Touchpoint | Before | After | Notes |
|---|---|---|---|
| Move (WASD/joy) | No player controller attached | `PlayerController._physics_process` moves the player relative to the camera | Player scene gains the script attachment |
| Camera | Camera3D script restored earlier (see repo history) | Unchanged | `ThirdPersonCamera.set_target(player)` now finds the player |
| NPCs | None | Minimal NPCs (Idle, then walk if waypoints set) | Out of scope: waypoint scheduling is a follow-up |

Internal change — no user-facing interaction redesign.

---

## Mandatory Reading

Files that MUST be read before implementing:

| Priority | File | Lines | Why |
|---|---|---|---|
| P0 | `scenes/main.tscn` | whole | Scene instantiation, ext/sub_resource syntax, load_steps rule, InputHandler/WorldTime/Player/Camera3D/StreetEnvironment/OpenWorld instance nodes |
| P0 | `scenes/player/player.tscn` | whole | Player node structure; where to attach `player_controller.gd` |
| P0 | `scripts/main.gd` | whole | Duplicate InputHandler/WorldTime creation to remove |
| P0 | `scripts/player_controller.gd` | whole | What the player script expects (input_handler path, camera path, movement API) |
| P0 | `scripts/pedestrian_ai.gd`, `scripts/npc_base.gd` | whole | NPC base class chain (`NpcBase` → `PedestrianAI` → `CharacterBody3D`) and available fields/methods |
| P1 | `scenes/environment/zone/city_center.tscn`, `scenes/environment/zone/outskirts.tscn` | whole | Zone instance patterns; where to instance the new NPC scene; load_steps updates |
| P1 | `scenes/environment/road.tscn`, `scenes/environment/road_network/road_straight.tscn`, `scenes/environment/street.tscn` | whole | PlaneMesh usage and the BoxShape3D extent pattern (`size = Vector3(8, 0.2, 20)`) |
| P1 | `scenes/environment/building.tscn` | whole | BoxMesh + empty BoxShape3D pattern (desired extent `size = Vector3(4, 3, 2)`) |
| P1 | Existing checker `D:\tmp\check-godot-parse.js`, `D:\tmp\check-material-wiring.js`, `D:\tmp\check-tscn-integrity.js` | whole | Checker conventions and invocation quirk |

## External Documentation

| Topic | Source | Key Takeaway |
|---|---|---|
| `PlaneMesh.size` type | https://docs.godotengine.org/en/stable/classes/class_planemesh.html | `size` is `Vector2`; the plane lies in the XZ plane |
| `BoxShape3D.size` type | https://docs.godotengine.org/en/stable/classes/class_boxshape3d.html | `size` is `Vector3` (full extents) |
| `CapsuleShape3D` properties | https://docs.godotengine.org/en/stable/classes/class_capsuleshape3d.html | Properties are `radius` and `height` |
| `load_steps` semantics | https://docs.godotengine.org/en/stable/classes/class_gdscene.html | `load_steps = ext_resources + sub_resources + 1` |
| `.tscn` text format | https://docs.godotengine.org/en/stable/tutorials/scripting/creating_and_using_text_resources.html | Tags: `[gd_scene]`, `[ext_resource]`, `[sub_resource]`, `[node]`; references `SubResource("id")` / `ExtResource("id")` |

No web research is required beyond the table; all needed facts are verifiable in the repo.

---

## Patterns to Mirror

### SCENE_TEXT_FORMAT

- `.tscn` files use CRLF line endings. `.gd` and `.tres` files use LF (note: `scripts/main.gd` currently has CRLF — do not "fix" it in this plan unless it breaks a checker).
- Scene text blocks: `[gd_scene load_steps=N format=3 id="..."]`, `[ext_resource type="X" id="..." path="res://..."]`, `[sub_resource type="X" id="..."]` followed by property lines, `[node name="..." type="..." parent="..."]` followed by property lines.
- References: `mesh = SubResource("id")`, `shape = SubResource("id")`, `script = ExtResource("id")`, `instance=ExtResource("id")`, `material_override = ExtResource("id")`.
- `load_steps = (# ext_resource) + (# sub_resource) + 1`.

Example (from `scenes/main.tscn`):

```
[gd_scene load_steps=10 format=3 id="uid://main-scene"]

[ext_resource type="PackedScene" id="uid://player-scene" path="res://scenes/player/player.tscn"]
[ext_resource type="Script" id="uid://main-script" path="res://scripts/main.gd"]

[sub_resource type="BoxMesh" id="building_mesh"]
size = Vector3(4, 3, 2)

[node name="Main" type="Node3D"]
script = ExtResource("uid://main-script")
```

### PLANE_MESH_SIZE_RULE

`PlaneMesh` size is `Vector2`. The plane lies in the XZ plane: `size = Vector2(width, length)`. A previous (wrong) `size = Vector3(a, b, 0)` becomes `size = Vector2(a, b)`.

### BOX_SHAPE_EXTENT_RULE

For `BoxShape3D`, `size = Vector3(x, y, z)` gives the full extents. To match a `BoxMesh` with `size = Vector3(4, 3, 2)`, use `size = Vector3(4, 3, 2)`. For a `PlaneMesh` with `Vector2(8, 20)` footprint (road-like surfaces), follow the existing road pattern: `size = Vector3(8, 0.2, 20)`.

### CAPSULE_SHAPE_RULE

`CapsuleShape3D` has `radius` and `height` (no `size`). For the player capsule: `radius = 0.5`, `height = 2.0`.

### MATERIAL_WIRING (already done, do not redo)

Scene materials are wired via `[ext_resource type="StandardMaterial3D" id="..." path="res://assets/materials/<name>.tres"]` and `material_override = ExtResource("id")`. Do not reintroduce empty `StandardMaterial3D` sub-resources.

### CHECKER_INVOCATION

Checker scripts live outside the repo in `D:\tmp`. Invoke with double backslashes:

```bash
node "D:\\tmp\\check-godot-parse.js"
```

(Plain `/tmp/...` paths fail in node on this machine.)

---

## Files to Change

| File | Action | Justification |
|---|---|---|
| `scenes/environment/street.tscn` | UPDATED | `ground_mesh` PlaneMesh size → `Vector2(8, 20)`; `ground_shape` BoxShape3D gets `size = Vector3(8, 0.2, 20)` |
| `scenes/environment/road.tscn` | UPDATED | `road_mesh` PlaneMesh size → `Vector2(8, 20)`; `road_collision` gets `size = Vector3(8, 0.2, 20)` |
| `scenes/environment/road_network/road_straight.tscn` | UPDATED | `road_straight_mesh` and `road_markings_mesh` sizes → `Vector2` |
| `scenes/environment/road_network/road_curve.tscn` | UPDATED | `curve_mesh` size → `Vector2(14.14, 14.14)` |
| `scenes/environment/road_network/road_intersection.tscn` | UPDATED | `intersection_mesh` size → `Vector2(20, 20)` |
| `scenes/environment/landmarks/chowrasta.tscn` | UPDATED | `plaza_mesh` size → `Vector2(8, 20)`; `plaza_collision` gets `size = Vector3(8, 0.2, 20)` |
| `scenes/environment/pieces/window_piece.tscn` | UPDATED | `glass_mesh` size → `Vector2(8, 20)`; `window_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/building.tscn` | UPDATED | `building_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/landmarks/bus_terminal.tscn` | UPDATED | `terminal_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/landmarks/district_collectorate.tscn` | UPDATED | `collectorate_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/landmarks/govt_college.tscn` | UPDATED | `college_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/landmarks/local_market.tscn` | UPDATED | `market_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/pieces/roof_piece.tscn` | UPDATED | `roof_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/pieces/wall_corner.tscn` | UPDATED | `corner_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/pieces/wall_piece.tscn` | UPDATED | `wall_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/vehicle/car.tscn` | UPDATED | `car_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/vehicle/motorcycle.tscn` | UPDATED | `motorcycle_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/urban_assets/bangla_signboard.tscn` | UPDATED | `signboard_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/urban_assets/electric_pole.tscn` | UPDATED | `pole_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/urban_assets/tea_stall.tscn` | UPDATED | `tea_stall_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/environment/urban_assets/water_tank.tscn` | UPDATED | `tank_collision` gets `size = Vector3(4, 3, 2)` |
| `scenes/player/player.tscn` | UPDATED | Attach `scripts/player_controller.gd` to the `Player` node via ext_resource + `script = ExtResource(...)`; `capsule_shape` gets `radius = 0.5`, `height = 2.0` |
| `scripts/main.gd` | UPDATED | Remove duplicate `InputHandler`/`WorldTime` creation (scene already defines them); keep TrafficAI, RandomEncounter, PolicePatrol, ShopInteraction, NpcRoutineScheduler creation |
| `scenes/npc/npc.tscn` | CREATED | Minimal NPC scene: root `CharacterBody3D` with `PedestrianAI` script, one BoxMesh body, one BoxShape3D collision |
| `scenes/environment/zone/city_center.tscn` | UPDATED | Add ext_resource for the NPC scene; instance 1–2 NPCs with translations; `load_steps` +1 |
| `scenes/environment/zone/outskirts.tscn` | UPDATED | Same as city_center (at least 1 NPC instance) |
| `D:\tmp\check-visibility.js` | CREATED (outside repo) | RED checker for this plan: PlaneMesh size type, shape extents, player script attachment, NPC scene existence/instances |

`door_piece.tscn` has no shape sub-resource (only two BoxMeshes) — intentionally unchanged.

---

## NOT Building

- Real textures / PBR texture assets (materials stay albedo-only StandardMaterial3D).
- Full NPC state machine (waypoints, schedules, daily routines). NPCs start Idle; waypoint movement is a follow-up.
- Combat, weapons, missions, wanted system.
- Physics extent redesign beyond matching the existing mesh intents.
- Any change to already-correct scenes (road_straight/curve/intersection collisions already have sizes).

---

## Step-by-Step Tasks

Task 1: Create the RED checker `D:\tmp\check-visibility.js`
- **ACTION**: Write a checker that fails on the current repo.
- **IMPLEMENT**: For every `.tscn` file: (a) no `[sub_resource type="PlaneMesh"]` block may be followed by `size = Vector3(`; (b) every `[sub_resource type="BoxShape3D"]` block must be followed by a `size = Vector3(` line; (c) every `[sub_resource type="CapsuleShape3D"]` block must contain `radius = ...` and `height = ...` lines; (d) in `scenes/player/player.tscn`, the `[node name="Player" type="CharacterBody3D"]` block must contain `script = ExtResource("...")`; (e) at least one `.tscn` must have an ext_resource path `res://scenes/npc/npc.tscn`, and at least one zone scene must instance it.
- **MIRROR**: Existing checker style (`check-tscn-integrity.js`, `check-camera-script.js`).
- **IMPORTS**: `fs`, `path` (Node built-ins).
- **GOTCHA**: Checker invocation needs double backslashes: `node "D:\\tmp\\check-visibility.js"`.
- **VALIDATE**: RED — checker exits 1 listing the violations (PlaneMesh size Vector3, shape sub_resources without size, player script missing, NPC scene missing).

Task 2: Fix PlaneMesh `size = Vector3(...)` → `Vector2(...)`
- **ACTION**: In the 7 files / 9 PlaneMesh sub-resources listed below, change only the `size =` line of the PlaneMesh block.
- **IMPLEMENT** (exact current → desired):
  - `scenes/environment/street.tscn` `ground_mesh`: `size = Vector3(8, 20, 0)` → `size = Vector2(8, 20)`
  - `scenes/environment/road.tscn` `road_mesh`: `size = Vector3(8, 20, 0)` → `size = Vector2(8, 20)`
  - `scenes/environment/road_network/road_straight.tscn` `road_straight_mesh`: `size = Vector3(8, 20, 0)` → `size = Vector2(8, 20)`
  - `scenes/environment/road_network/road_straight.tscn` `road_markings_mesh`: `size = Vector3(0.5, 20, 0)` → `size = Vector2(0.5, 20)`
  - `scenes/environment/road_network/road_curve.tscn` `curve_mesh`: `size = Vector3(14.14, 14.14, 0)` → `size = Vector2(14.14, 14.14)`
  - `scenes/environment/road_network/road_intersection.tscn` `intersection_mesh`: `size = Vector3(20, 20, 0)` → `size = Vector2(20, 20)`
  - `scenes/environment/landmarks/chowrasta.tscn` `plaza_mesh`: `size = Vector3(8, 20, 0)` → `size = Vector2(8, 20)`
  - `scenes/environment/pieces/window_piece.tscn` `glass_mesh`: `size = Vector3(8, 20, 0)` → `size = Vector2(8, 20)`
- **MIRROR**: Existing sub_resource block syntax; keep CRLF line endings.
- **IMPORTS**: none.
- **GOTCHA**: Only the PlaneMesh `size` lines change; BoxShape3D sizes are Vector3 and are handled in Task 3.
- **VALIDATE**: `node "D:\\tmp\\check-visibility.js"` no longer flags these; `check-godot-parse.js` still OK.

Task 3: Add missing extents to shape sub-resources
- **ACTION**: Add the missing `size = ...` lines (BoxShape3D) or `radius`/`height` (CapsuleShape3D) to the empty shape sub-resources.
- **IMPLEMENT** (id → added property):
  - `building.tscn` `building_collision` → `size = Vector3(4, 3, 2)`
  - `bus_terminal.tscn` `terminal_collision` → `size = Vector3(4, 3, 2)`
  - `district_collectorate.tscn` `collectorate_collision` → `size = Vector3(4, 3, 2)`
  - `govt_college.tscn` `college_collision` → `size = Vector3(4, 3, 2)`
  - `local_market.tscn` `market_collision` → `size = Vector3(4, 3, 2)`
  - `roof_piece.tscn` `roof_collision` → `size = Vector3(4, 3, 2)`
  - `wall_corner.tscn` `corner_collision` → `size = Vector3(4, 3, 2)`
  - `wall_piece.tscn` `wall_collision` → `size = Vector3(4, 3, 2)`
  - `window_piece.tscn` `window_collision` → `size = Vector3(4, 3, 2)`
  - `bangla_signboard.tscn` `signboard_collision` → `size = Vector3(4, 3, 2)`
  - `electric_pole.tscn` `pole_collision` → `size = Vector3(4, 3, 2)`
  - `tea_stall.tscn` `tea_stall_collision` → `size = Vector3(4, 3, 2)`
  - `water_tank.tscn` `tank_collision` → `size = Vector3(4, 3, 2)`
  - `car.tscn` `car_collision` → `size = Vector3(4, 3, 2)`
  - `motorcycle.tscn` `motorcycle_collision` → `size = Vector3(4, 3, 2)`
  - `chowrasta.tscn` `plaza_collision` → `size = Vector3(8, 0.2, 20)` (matches the plaza PlaneMesh footprint 8×20, following the road pattern)
  - `road.tscn` `road_collision` → `size = Vector3(8, 0.2, 20)` (matches `road_mesh` footprint 8×20)
  - `street.tscn` `ground_shape` → `size = Vector3(8, 0.2, 20)` (matches `ground_mesh` footprint 8×20)
  - `scenes/player/player.tscn` `capsule_shape` (CapsuleShape3D) → add `radius = 0.5` and `height = 2.0`
- **MIRROR**: Existing sized shape blocks, e.g. `road_straight.tscn`: `size = Vector3(8, 0.2, 20)`.
- **IMPORTS**: none.
- **GOTCHA**: `load_steps` counts do not change (sub_resource count unchanged).
- **VALIDATE**: `check-visibility.js` no longer flags missing shape extents.

Task 4: Attach `player_controller.gd` to the Player node in `scenes/player/player.tscn`
- **ACTION**: Add an ext_resource for the player controller script and set `script = ExtResource(...)` on the `[node name="Player" type="CharacterBody3D"]` block.
- **IMPLEMENT**:
  - Add after the existing ext_resource block: `[ext_resource type="Script" id="uid://player-controller-script" path="res://scripts/player_controller.gd"]`
  - In the Player node block, add: `script = ExtResource("uid://player-controller-script")`
  - `load_steps` 3 → 4 (one ext added).
- **MIRROR**: `scenes/main.tscn` ext_resource + node `script = ExtResource("uid://main-script")` pattern.
- **IMPORTS**: none.
- **GOTCHA**: `player_controller.gd` `_ready()` expects the InputHandler at `/root/Main/InputHandler` (fixed earlier in this repo) and the camera at `../Camera3D` relative to the Player node; both hold with the current main scene layout.
- **VALIDATE**: `check-visibility.js` assertion (d) passes; `check-godot-parse.js` OK.

Task 5: Remove duplicate `InputHandler`/`WorldTime` creation in `scripts/main.gd`
- **ACTION**: `main.tscn` already defines `InputHandler` (with `input_handler.gd`) and `WorldTime` (with `world_time.gd`) nodes. `main.gd::_ready()` also creates new `InputHandler`/`WorldTime` nodes (via `InputHandler.new()` / `WorldTime.new()`), producing duplicates.
- **IMPLEMENT**:
  - Remove the input handler creation block (`input_handler = InputHandler.new()`, `add_child(input_handler)`, `input_handler.name = "InputHandler"`).
  - Remove the world time creation block (`world_time = WorldTime.new()`, `add_child(world_time)`, `world_time.name = "WorldTime"`).
  - Keep creation of TrafficAI, RandomEncounter, PolicePatrol, ShopInteraction, NpcRoutineScheduler (not present in the scene).
  - In `_ready()`, resolve the existing scene nodes if needed: `input_handler = get_node("/root/Main/InputHandler") as InputHandler` (or guard its use in `_process` with a null check).
- **MIRROR**: `scripts/main.gd` existing code style (tabs).
- **IMPORTS**: none.
- **GOTCHA**: Do not remove the scene-side InputHandler/WorldTime nodes in `main.tscn`; only the duplicate creation in `main.gd` goes away.
- **VALIDATE**: `check-input-handler-path.js` and `check-inputmap.js` still pass; no `.gd` file may contain `"/root/InputHandler"` (already enforced).

Task 6: Create the minimal NPC scene `scenes/npc/npc.tscn`
- **ACTION**: New scene with a `CharacterBody3D` root carrying the `PedestrianAI` script, a simple BoxMesh body, and a matching BoxShape3D collision.
- **IMPLEMENT**:
  ```
  [gd_scene load_steps=4 format=3 id="uid://npc-scene"]

  [ext_resource type="Script" id="uid://pedestrian-ai-script" path="res://scripts/pedestrian_ai.gd"]

  [sub_resource type="BoxMesh" id="npc_mesh"]
  size = Vector3(0.8, 1.6, 0.8)

  [sub_resource type="BoxShape3D" id="npc_collision"]
  size = Vector3(0.8, 1.6, 0.8)

  [node name="Npc" type="CharacterBody3D"]
  script = ExtResource("uid://pedestrian-ai-script")

  [node name="MeshInstance3D" type="MeshInstance3D" parent="."]
  mesh = SubResource("npc_mesh")

  [node name="CollisionShape3D" type="CollisionShape3D" parent="."]
  shape = SubResource("npc_collision")
  ```
  - `load_steps=4` (1 ext + 2 sub + 1).
- **MIRROR**: Existing scene files (CRLF endings).
- **IMPORTS**: none.
- **GOTCHA**: `PedestrianAI` extends `NpcBase` extends `CharacterBody3D`; the root node type must be `CharacterBody3D`. NPCs start Idle (no waypoint); movement is a follow-up.
- **VALIDATE**: Checker (e) finds the new scene.

Task 7: Instance the NPC scene in the zone scenes
- **ACTION**: Add an ext_resource for `res://scenes/npc/npc.tscn` in `scenes/environment/zone/city_center.tscn` and `scenes/environment/zone/outskirts.tscn`, and instance one NPC each with a fixed translation (choose positions that do not overlap roads/buildings, e.g. `Vector3(0, 0, 15)` in city_center and `Vector3(0, 0, -15)` in outskirts).
- **IMPLEMENT**:
  - city_center.tscn: add `[ext_resource type="PackedScene" id="uid://npc-scene" path="res://scenes/npc/npc.tscn"]`; add node:
    `[node name="NpcPedestrian" parent="." instance=ExtResource("uid://npc-scene")]` followed by `translation = Vector3(0, 0, 15)`; bump `load_steps` 9 → 10.
  - outskirts.tscn: add the same ext_resource; add one instance node (e.g. `translation = Vector3(0, 0, -15)`); bump `load_steps` 4 → 5.
- **MIRROR**: Existing instance nodes in city_center.tscn (e.g. `[node name="CityShop1" parent="." instance=ExtResource("uid://building-scene")]`).
- **IMPORTS**: none.
- **GOTCHA**: Keep CRLF; update `load_steps` after adding ext_resources.
- **VALIDATE**: `check-visibility.js` assertion (e) passes; `check-tscn-integrity.js` load_steps check passes.

Task 8: Re-run the full checker suite
- **ACTION**: Run every checker.
- **VALIDATE**: All green (see Validation Commands).

---

## Testing Strategy

### Static checker tests (the project's test approach)

| # | Guarantee | Test file / command | Type | Result |
|---|---|---|---|---|
| 1 | No PlaneMesh sub_resource uses a Vector3 size | `D:\tmp\check-visibility.js` | unit (static) | PASS after Task 2 |
| 2 | Every BoxShape3D has a `size = Vector3(...)`; every CapsuleShape3D has `radius`/`height` | `D:\tmp\check-visibility.js` | unit (static) | PASS after Task 3 |
| 3 | player.tscn Player node has a `script = ExtResource(...)` resolving to `res://scripts/player_controller.gd` | `D:\tmp\check-visibility.js` | unit (static) | PASS after Task 4 |
| 4 | An NPC scene exists (ext path `res://scenes/npc/npc.tscn`) and zone scenes instance it | `D:\tmp\check-visibility.js` | unit (static) | PASS after Tasks 6–7 |
| 5 | Scene text format still valid (parse, id references, load_steps) | `D:\tmp\check-godot-parse.js`, `D:\tmp\check-tscn-integrity.js` | unit (static) | PASS |
| 6 | Existing behaviors (input map, street ground, player texture, material wiring, camera script, input-handler paths) unchanged | existing checkers | regression | PASS |

### Edge Cases Checklist

- [ ] PlaneMesh blocks with no `size` line at all are still flagged (checker requires Vector2 size).
- [ ] BoxShape3D blocks with a wrong-type size (`Vector2`) are flagged.
- [ ] CapsuleShape3D without radius/height is flagged.
- [ ] player.tscn without the Player script attachment is flagged.
- [ ] Zone scenes without NPC instances are flagged.
- [ ] CRLF line endings preserved in all edited `.tscn` files.

---

## Validation Commands

Run from the project root. Checker paths need double backslashes:

```bash
node "D:\\tmp\\check-visibility.js"          # new RED checker (after creation)
node "D:\\tmp\\check-godot-parse.js"
node "D:\\tmp\\check-input-fix.js"
node "D:\\tmp\\check-inputmap.js"
node "D:\\tmp\\check-gdscript.js"
node "D:\\tmp\\check-street-ground.js"
node "D:\\tmp\\check-player-texture.js"
node "D:\\tmp\\check-static-body-mesh.js"
node "D:\\tmp\\check-material-wiring.js"
node "D:\\tmp\\check-camera-script.js"
node "D:\\tmp\\check-input-handler-path.js"
node "D:\\tmp\\check-tscn-integrity.js"
```

Expected: all print OK (counts of files as reported by each checker) and exit 0. RED evidence for `check-visibility.js`: exit 1 with messages for the Vector3 PlaneMesh sizes, shape sub_resources without size, missing player script, and missing NPC scene/instances.

Runtime verification is NOT PERFORMED (no Godot binary in the sandbox); correctness is enforced by the static checkers.

---

## Acceptance Criteria

- [ ] No `.tscn` file contains a `PlaneMesh` sub_resource with `size = Vector3(...)`.
- [ ] Every `BoxShape3D` sub_resource has a `size = Vector3(...)`; the player `CapsuleShape3D` has `radius` and `height`.
- [ ] `scenes/player/player.tscn` `Player` node has `script = ExtResource("uid://player-controller-script")` pointing to `res://scripts/player_controller.gd`.
- [ ] `scenes/npc/npc.tscn` exists with a `PedestrianAI` script attached; `city_center.tscn` and `outskirts.tscn` instance it.
- [ ] `scripts/main.gd` no longer creates duplicate `InputHandler`/`WorldTime` nodes.
- [ ] All existing checkers still pass; `check-visibility.js` passes.
- [ ] All edited `.tscn` files keep CRLF line endings.

---

## Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Wrong Vector2 interpretation (width/length swapped) | Medium | Roads appear rotated 90° | Follow existing `Vector3(a, b, 0)` → `Vector2(a, b)` convention; static checker enforces the type only |
| NPC scene root type mismatch (script requires CharacterBody3D) | Low | NPC scene fails to load | Checker (e) and parse checker catch; scene root set to CharacterBody3D per `NpcBase` inheritance |
| Zone NPC positions overlapping roads/buildings | Medium | NPCs inside geometry | Choose positions after reviewing zone translations; checker does not verify positions (documented decision) |
| `main.gd` edit breaks pause handling via `input_handler` | Medium | Pause stops working | Resolve `input_handler` from the scene node; keep null-guard in `_process` |
| Line-ending corruption on edited `.tscn` files | Medium | Godot may still load, but repo convention broken | Preserve CRLF (edit tool matches existing endings) |

---

## Notes

- Prerequisites already completed in earlier commits (do not redo): camera scene repair (`scenes/camera/camera.tscn` — ThirdPersonCamera script restored, invalid `Environment` sub_resource removed), material wiring of scene StandardMaterial3D sub_resources to the `.tres` library, and the `/root/Main/InputHandler` path fix in player_controller/third_person_camera/vehicle_controller.
- After implementation, update `.claude/PRPs/reports/maijdee-open-world-report.md` (new "world-visibility" section, mirroring the "Material Wiring Task (added later)" convention) and push the branch.
- `door_piece.tscn` has no shape sub-resource (only BoxMeshes) — intentionally unchanged.
- `road_straight_collision`, `road_curve_collision`, and `road_intersection_collision` already have sizes; do not touch them.
- Known remaining gaps (unchanged by this plan): degenerate/placeholder collision extents where no mesh intent exists, procedural player texture, no real textures, runtime verification needs a Godot 4.8 binary.

---

## Completion Checklist

- [ ] Plan written to `.claude/PRPs/plans/world-visibility.plan.md`
- [ ] RED checker `D:\tmp\check-visibility.js` created and shown failing
- [ ] Tasks 2–7 implemented; checker GREEN
- [ ] Full checker suite green
- [ ] Implementation report updated
- [ ] Branch pushed

---

## Report to User

```
## Plan Created

- **File**: .claude/PRPs/plans/world-visibility.plan.md
- **Source PRD**: .claude/PRPs/plans/completed/maijdee-open-world.plan.md
- **PRD Phase**: Phase 1 (visual prototype) / Phase 4 (living-city NPC systems)
- **Complexity**: Medium
- **Scope**: 20 .tscn files, 1 new NPC scene, edits to scripts/main.gd, 1 new checker
- **Key Patterns**: PlaneMesh size is Vector2; BoxShape3D size is Vector3; load_steps = ext + sub + 1; .tscn CRLF / .gd LF
- **External Research**: PlaneMesh/BoxShape3D/load_steps docs
- **Risks**: top risk is Vector2 interpretation (road rotation); mitigated by following the Vector3(a, b, 0) → Vector2(a, b) convention
- **Confidence Score**: 7/10 — static checkers cover all decisions; runtime confirmation still needs a Godot binary
```

> Next step: run `/prp-implement .claude/PRPs/plans/world-visibility.plan.md` to execute this plan.
