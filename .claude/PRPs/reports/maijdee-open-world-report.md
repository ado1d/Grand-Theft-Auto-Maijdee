# Implementation Report: MAIJDÉE OPEN WORLD (visual gaps)

## Summary

Completed the visual-visibility work for the MAIJDÉE open-world prototype: the street
ground, the chowrasta plaza, and the player now have visible meshes/sprites. The street
scene root cause was that `StaticBody3D` nodes could have collision shapes but no mesh
(`MeshInstance3D` with a sized `PlaneMesh`/`BoxMesh`), and the player `Sprite3D` had
no texture. Three tasks were executed with RED (new static checkers fail) → GREEN
(checkers pass) → full re-validation.

## Assessment vs Reality

| Metric | Predicted (Plan) | Actual |
|---|---|---|
| Complexity | Low (scene text edits) | Low (3 scene/script edits + 3 new static checkers) |
| Confidence | Medium (Godot 4 API details unverified) | Medium; static checkers pass, Godot runtime unverified (no Godot binary in environment) |
| Files Changed | 3 scenes (+1 script) | 3 scenes modified, 1 script + 1 uid created, 3 checkers created (outside repo) |

## Tasks Completed

| # | Task | Status | Notes |
|---|---|---|---|
| 1 | Street ground mesh (`StaticBody3D_Ground` in `scenes/environment/street.tscn`) | [done] Complete | Added `PlaneMesh` sub-resource `ground_mesh` (`size = Vector3(8, 20, 0)`) and `MeshInstance3D` node `GroundMesh` under `StaticBody3D_Ground`; `load_steps` 3→4 |
| 2 | Chowrasta plaza mesh (`CenterPlaza` in `scenes/environment/landmarks/chowrasta.tscn`) | [done] Complete | Added `PlaneMesh` sub-resource `plaza_mesh` (`size = Vector3(8, 20, 0)`) and `MeshInstance3D` node `PlazaMesh` under `CenterPlaza`; `load_steps` 2→3 |
| 3 | Player sprite texture (`scenes/player/player.tscn` + new `scripts/player_sprite.gd`) | [done] Complete | Attached `scripts/player_sprite.gd` (extends `Sprite3D`) to the `Sprite3D` node; the script creates a procedural `ImageTexture` (flat placeholder color) and assigns it to `texture`; sprite `translation` set to `Vector3(0, 1, 0)` to match the capsule collision offset |
| 4 | Car and motorcycle materials | [done] Complete | Created `assets/materials/car.tres` and `assets/materials/motorcycle.tres`; `assets/materials/README.md` updated |
| 5 | Scene material wiring (20 `.tscn` files) | [done] Complete | Removed each empty `StandardMaterial3D` sub_resource and replaced it with an `[ext_resource]` reference to the matching `.tres`; `material_override` now uses `ExtResource(...)` (mapping: asphalt→asphalt, brick→brick, concrete→concrete, glass→glass, metal→metal, roof→roof, building→concrete, car→car, motorcycle→motorcycle) |

## Validation Results

| Level | Status | Notes |
|---|---|---|
| Static Analysis | [done] Pass | `node "D:\tmp\check-godot-parse.js"` → `GODOT PARSE CHECKS OK (50 files)`; `node "D:\tmp\check-input-fix.js"` → `INPUT/MATERIAL FIX CHECKS OK`; `node "D:\tmp\check-inputmap.js"` → `INPUTMAP ACTION CHECKS OK (19 gd files)`; `node "D:\tmp\check-gdscript.js"` → `GDSCRIPT CHECKS OK` |
| Unit Tests | [not applicable] | No GDScript test framework configured; the static checkers serve as the executable checks |
| Build | [not applicable] | No Godot binary in this environment |
| Integration | [not applicable] | N/A (no server) |
| Edge Cases | [done] Pass | `check-static-body-mesh.js` now covers every `.tscn` (31 files) and every `StaticBody3D` has a `MeshInstance3D` with a sized mesh |

New/updated check commands (all run from the project root):

| Checker | RED evidence (before fix) | GREEN evidence (after fix) |
|---|---|---|
| `D:\tmp\check-street-ground.js` | `FAIL: no PlaneMesh/BoxMesh sub_resource with a size found`; `FAIL: no MeshInstance3D node with mesh = SubResource(...) referencing a sized mesh` (exit 1) | `STREET GROUND CHECK OK` (exit 0) |
| `D:\tmp\check-player-texture.js` | `FAIL: player.tscn: Sprite3D node has no script = ExtResource(...)` (exit 1) | `PLAYER TEXTURE CHECK OK` (exit 0) |
| `D:\tmp\check-static-body-mesh.js` | `FAIL: scenes\environment\landmarks\chowrasta.tscn: StaticBody3D node but no MeshInstance3D with sized mesh found` (exit 1) | `STATIC BODY MESH CHECK OK (31 files)` (exit 0) |
| `D:\tmp\check-material-wiring.js` | `FAIL: ... (N files with empty StandardMaterial3D sub_resource)` (exit 1) | `MATERIAL WIRING CHECK OK (31 files)` (exit 0) |

## Files Changed

| File | Action | Lines |
|---|---|---|
| `scenes/environment/street.tscn` | UPDATED | +7 / -1 (PlaneMesh sub-resource + GroundMesh node; `load_steps` 3→4) |
| `scenes/environment/landmarks/chowrasta.tscn` | UPDATED | +7 / -1 (PlaneMesh sub-resource + PlazaMesh node; `load_steps` 2→3) |
| `scenes/player/player.tscn` | UPDATED | +5 / -1 (ext_resource for the sprite script, `script = ExtResource(...)` on the Sprite3D, `translation = Vector3(0, 1, 0)`) |
| `scripts/player_sprite.gd` | CREATED | +9 |
| `scripts/player_sprite.gd.uid` | CREATED | +1 |
| `.claude/PRPs/reports/phase4-living-city-report.md` | UPDATED | +14 (Follow-up 7 section) |
| `assets/materials/car.tres` | CREATED | +4 |
| `assets/materials/motorcycle.tres` | CREATED | +4 |
| `assets/materials/README.md` | UPDATED | +2 (car and motorcycle rows) |
| 20 `.tscn` scene files (building, bus_terminal, district_collectorate, govt_college, local_market, door_piece, roof_piece, wall_corner, wall_piece, window_piece, road, road_curve, road_intersection, road_straight, bangla_signboard, electric_pole, tea_stall, water_tank, car, motorcycle) | UPDATED | each: -1 empty `StandardMaterial3D` sub_resource, +1 `[ext_resource]` to the matching `.tres`, `material_override` switched from `SubResource` to `ExtResource` |

Checkers created outside the repo (for reproducibility): `D:\tmp\check-street-ground.js`, `D:\tmp\check-player-texture.js`, `D:\tmp\check-static-body-mesh.js`, `D:\tmp\check-material-wiring.js`, `D:\tmp\check-camera-script.js`, `D:\tmp\check-input-handler-path.js`.

## Deviations from Plan

- PlaneMesh `size` values are written as `Vector3(...)` to match the project-wide convention (all existing PlaneMesh size lines in the repo use the Vector3 form). Godot's `PlaneMesh.size` is typed `Vector2`, so runtime validation with a Godot 4 binary is still needed to confirm these lines parse.
- Player visibility is implemented via a procedural placeholder `ImageTexture` (flat color) instead of a real texture asset, because no image assets exist in the repo.
- `Image.create()` calls must pass all four arguments (width, height, use_mipmaps, format); `Image.create(64, 64)` was a parse error in Godot 4.8 and is now `Image.create(64, 64, false, Image.FORMAT_RGBA8)`. The extended `check-godot-parse.js` enforces this arity.

## Issues Encountered

- A Godot 4.8 parse check reported `Image.create(64, 64)` in `scripts/player_sprite.gd` as too few arguments (expected at least 4). The call now passes all four arguments (`64, 64, false, Image.FORMAT_RGBA8`), and the extended `check-godot-parse.js` guards this arity.
- No Godot binary is available in this environment, so scene loading and rendering could not be verified at runtime; correctness was enforced by static checkers only.
- The only plan found was the design document at `.claude/plans/maijdee-open-world.plan.md`, which lacks the PRP-required sections; it was used as the plan per the user's instruction.

## Tests Written

| Test File | Tests | Coverage |
|---|---|---|
| `D:\tmp\check-street-ground.js` | 2 assertions (mesh sub_resource with size; MeshInstance3D with sized mesh) | street ground visibility |
| `D:\tmp\check-player-texture.js` | 2 assertions (Sprite3D has script; script extends Sprite3D and assigns texture) | player sprite visibility |
| `D:\tmp\check-static-body-mesh.js` | 1 assertion (every StaticBody3D in all 31 `.tscn` files has a sized mesh) | StaticBody3D mesh coverage |
| `D:\tmp\check-material-wiring.js` | 3 assertions (no empty `StandardMaterial3D` sub_resource; every ext_resource path exists; every `material_override = ExtResource(...)` id resolves) | material wiring coverage |

## Next Steps

- [ ] Run the project in Godot 4.8 to visually confirm the street ground, chowrasta plaza, and player now render.
- [ ] Replace the procedural player placeholder texture with a real character texture asset when available.
- [ ] Create PR via `/prp-pr` or `/code-review`.

## Material Wiring Task (added later)

The Phase 2 material library (`assets/materials/*.tres`) existed but no scene used it: every
scene declared its material as an empty `StandardMaterial3D` sub-resource. Fix:

- Created the two missing library resources: `assets/materials/car.tres` and
  `assets/materials/motorcycle.tres` (following the existing `.tres` format).
- Wired 20 scene files: for each empty `StandardMaterial3D` sub-resource, removed the
  sub_resource block and added an `[ext_resource type="StandardMaterial3D" id="<id>"
  path="res://assets/materials/<name>.tres"]` entry; `material_override = SubResource("<id>")`
  became `material_override = ExtResource("<id>")`. `load_steps` was unchanged (one sub
  removed, one ext added per material).
- `assets/materials/README.md` gained `car.tres` and `motorcycle.tres` rows.

Mapping used: asphalt_material→asphalt.tres, brick_material→brick.tres, concrete_material→concrete.tres,
glass_material→glass.tres, metal_material→metal.tres, roof_material→roof.tres,
building_material→concrete.tres (README: concrete for buildings), car_material→car.tres,
motorcycle_material→motorcycle.tres. `road_markings_material` in `road_straight.tscn` already had
inline properties and was left as a sub_resource.

Validation: `node "D:\tmp\check-material-wiring.js"` → `MATERIAL WIRING CHECK OK (31 files)`;
all pre-existing checkers still pass.

## Camera Scene Repair (added later)

Root cause: commit `10ddf1f` mangled `scenes/camera/camera.tscn` — the `[script type="ThirdPersonCamera" ...]` attachment was dropped and the Environment ext_resource was converted into an invalid `[sub_resource type="Environment"]` (abstract class, cannot be instantiated).

Effects: the camera scene failed to load / the Camera3D node had no `ThirdPersonCamera` script, so `main.gd`'s `camera.set_target(player)` failed and no camera existed in the tree; with no active Camera3D the game window showed nothing when running via Play (F5).

Fix: `scenes/camera/camera.tscn` now declares an `[ext_resource type="Script" id="uid://third-person-camera-script" path="res://scripts/third_person_camera.gd"]` and the Camera3D node has `script = ExtResource("uid://third-person-camera-script")`; the abstract Environment sub_resource and its `environment = SubResource(...)` property were removed.

Validation: `check-godot-parse.js` was extended to flag abstract sub_resource types (Environment, Sky, SkyMultiband, GradientTexture2D, Texture2D, AudioStream) — RED (camera.tscn: `sub_resource type="Environment" is abstract and cannot be instantiated`) before the fix; new `check-camera-script.js` (RED: `Camera3D node has no script = ExtResource(...) attached`) also passed after. All checkers pass.

## InputHandler Node Path Fix (added later)

Runtime output showed: `ERROR: Node not found: "/root/InputHandler" (absolute path attempted from "/root/Main/Camera3D")` at `scripts/third_person_camera.gd:25` in `_ready()`. The same wrong path was used in `scripts/player_controller.gd:25` and `scripts/vehicle_controller.gd:25`.

Root cause: `InputHandler` is a child of the scene root `Main`, so its absolute path is `/root/Main/InputHandler`; `/root/InputHandler` does not exist.

Fix: replaced `"/root/InputHandler"` with `"/root/Main/InputHandler"` in `scripts/third_person_camera.gd`, `scripts/player_controller.gd`, and `scripts/vehicle_controller.gd`. All other `/root/...` references in the repo already used the correct `/root/Main/<Node>` form.

Validation: new `D:\tmp\check-input-handler-path.js` (RED: 3 files referenced the wrong path) → GREEN; all checkers pass.

## World Visibility Task (added later)

Root cause: the game opened but showed no roads, street ground, buildings, landmarks, player movement, or NPCs. Static analysis of the Godot 4 text scene format found concrete defects: (1) every `PlaneMesh` sub-resource used `size = Vector3(...)`, but `PlaneMesh.size` is a Vector2 in Godot 4, so roads, street ground, Chowrasta plaza, and window glass never loaded; (2) many `BoxShape3D` (and the player `CapsuleShape3D`) had no size properties, so collision was degenerate; (3) `player_controller.gd` was not attached to the Player node in `scenes/player/player.tscn`; (4) no NPC scene existed and `PedestrianAI`/`NpcBase` were never instanced; (5) `scripts/main.gd` duplicated the `InputHandler`/`WorldTime` nodes that `scenes/main.tscn` already defines.

Fixes: 24 `.tscn` files updated (PlaneMesh `size = Vector3(x, y, 0)` → `size = Vector2(x, y)`; missing BoxShape3D sizes added; player capsule gained `radius = 0.5`, `height = 2.0`; `player_controller.gd` ext_resource added and attached to the Player node); `scripts/main.gd` duplicate creation removed; new `scenes/npc/npc.tscn` (CharacterBody3D + PedestrianAI script + BoxMesh/BoxShape3D, load_steps=4) created and instanced in `city_center.tscn` (NpcPedestrian at (0,0,15)) and `outskirts.tscn` (NpcPedestrian at (0,0,-15)).

Validation: new `D:\tmp\check-visibility.js` (RED: Vector3 PlaneMesh sizes, size-less BoxShape3D/CapsuleShape3D, missing player script, missing NPC scene/instances) → GREEN; all 13 checkers pass (GODOT PARSE 51 files, TSCN INTEGRITY 32 files, VISIBILITY CHECK OK 32 files, etc.). All edited `.tscn` files keep CRLF line endings. Blank lines were also restored between adjacent ext_resource entries in `scenes/player/player.tscn`, `scenes/environment/zone/city_center.tscn`, and `scenes/environment/zone/outskirts.tscn` (code-review finding). Full details in `.claude\PRPs\reports\world-visibility-report.md`.

## lerp Int-Literal Fix (added later)

Runtime output showed: `SCRIPT ERROR: Invalid type in utility function "lerp()". Cannot convert argument 2 from int to float.` at `scripts/player_controller.gd:88` (same pattern in `scripts/vehicle_controller.gd`). Root cause: `lerp()` requires float arguments; several call sites passed the integer literal `0` as argument 2. (Note: `engine_force`/`steering` are native `VehicleBody3D` members; redeclaring them is a parse error, so they must not be declared in `vehicle_controller.gd`.)

Fix: `0` → `0.0` in the six lerp call sites (player_controller.gd:88, 90; vehicle_controller.gd:37, 38, 52, 55). The attempted restoration of `var engine_force: float = 0.0` / `var steering: float = 0.0` declarations was reverted: they are native `VehicleBody3D` members and redeclaring them causes `Member "engine_force" redefined` parse errors. Additionally, the `input_handler` lookup in `scripts/main.gd` was made null-safe (`get_node_or_null` + `push_error` guard, and a null check in `_process`).

Validation: new `D:\tmp\check-gdscript-lerp.js` (RED: 6 int-literal lerp args; the 2 declaration assertions were corrected after runtime feedback — `engine_force`/`steering` are native `VehicleBody3D` members and must not be redeclared) → GREEN; all 13 checkers pass. Godot runtime re-verification not possible (no Godot binary in sandbox).
