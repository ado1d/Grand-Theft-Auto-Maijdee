# Plan: Shaheed Minar Road Landmark — Real Maijdee Town

## Summary

Create a self-contained Godot 4 landmark scene that recreates the Shaheed Minar Road
Street View (22.86685 N, 91.09892 E, Noakhali): a long red-brick 3-storey academic
building with arched verandas and white trim, a brick boundary wall with iron fence
and gate, mature trees, electric poles with criss-crossing wires, and a wide asphalt
road with parked trucks, rickshaws and pedestrians. Uses only existing project
primitives, textures, materials and scene patterns.

## User Story

As a player, I want to walk down the real Shaheed Minar Road in Maijdee, so that the
open world feels like the real town.

## Problem → Solution

Generic modular shophouses scattered on a grid → a recognizable landmark street built
from the Street View reference (building massing, veranda arches, boundary wall +
fence, trees, wires, wide road, traffic).

## Metadata

- **Complexity**: Medium–High
- **Source**: Google Maps Street View (Shaheed Minar Rd, Noakhali) + user screenshot
- **Estimated files**: 14–16 (3 materials, 6 scenes, 1 checker, 2 docs, 1 composite)

---

## Mandatory Reading

| Priority | File | Why |
|---|---|---|
| P0 | `scenes/environment/landmarks/govt_college.tscn` | Landmark scene conventions |
| P0 | `scenes/environment/road_network/road_straight.tscn` | Road/sidewalk/marking structure |
| P0 | `scenes/environment/urban_assets/electric_pole.tscn`, `cable_span.tscn` | Overhead wires |
| P0 | `assets/materials/brick.tres`, `plaster.tres` | Material .tres format with textures |
| P0 | `assets/textures/plaster_white.png` | White trim texture (already exists) |
| P1 | `scenes/environment/pieces/wall_piece.tscn`, `window_piece.tscn` | Modular pieces to extend |
| P1 | `scenes/npc/npc.tscn` | Pedestrian model instancing |
| P1 | `scenes/environment/zone/open_world.tscn` | Where the landmark is instanced |
| P2 | `D:\tmp\check-*.js` (25 checkers) | Validation gates |

## Patterns to Mirror

### MATERIAL (.tres with texture)
```gdscript
[gd_resource type="StandardMaterial3D" load_steps=2 format=3 id="uid://plaster-white-material"]
[ext_resource type="Texture2D" id="albedo" path="res://assets/textures/plaster_white.png"]
[resource]
albedo_color = Color(1, 1, 1, 1)
albedo_texture = ExtResource("albedo")
uv1_scale = Vector3(2, 2, 2)
roughness = 0.9
metallic = 0.0
```

### SCENE HEADER / LOAD STEPS
```
[gd_scene load_steps=N format=3 id="uid://unique-scene-id"]
# load_steps = ext_resources + sub_resources + 1
```

### STATIC BODY CHECKER RULE
```
[sub_resource type="BoxMesh" id="x"] size = Vector3(...)
[sub_resource type="BoxShape3D" id="y"] size = Vector3(...)
[node name="Body" type="StaticBody3D"]
[node name="Mesh" type="MeshInstance3D" parent="Body"] mesh = SubResource("x")
```

### INSTANCING PROPS / NPCs
```
[ext_resource type="PackedScene" id="uid://npc-scene" path="res://scenes/npc/npc.tscn"]
[node name="Npc1" parent="." instance=ExtResource("uid://npc-scene")]
translation = Vector3(...)
```

## Files to Change

| File | Action |
|---|---|
| `assets/materials/plaster_white.tres` | CREATE — white trim |
| `assets/materials/brick_red_large.tres` | CREATE — brick with higher UV scale |
| `scenes/environment/urban_assets/boundary_wall.tscn` | CREATE — 4 m brick base + cap + iron fence |
| `scenes/environment/urban_assets/tree.tscn` | CREATE — trunk + foliage clusters |
| `scenes/environment/pieces/arch_veranda_piece.tscn` | CREATE — arch bay with columns + voussoirs |
| `scenes/vehicle/truck.tscn` | CREATE — static truck prop |
| `scenes/vehicle/rickshaw.tscn` | CREATE — static CNG/cycle rickshaw prop |
| `scenes/environment/road_network/road_wide.tscn` | CREATE — ~14 m wide road variant |
| `scenes/environment/landmarks/academic_building.tscn` | CREATE — red-brick 3-storey building with verandas |
| `scenes/environment/landmarks/shaheed_minar_road.tscn` | CREATE — composite street scene |
| `scenes/environment/zone/open_world.tscn` | UPDATE — instance landmark at (120, 0, 0) |
| `scenes/environment/landmarks/README.md` | UPDATE — document landmark |
| `D:\tmp\check-shaheed-minar.js` | CREATE — regression checker |
| `.claude/PRPs/reports/shaheed-minar-road-report.md` | CREATE — implementation report |

## NOT Building

- Exact geospatial / OSM replication of Noakhali
- Interiors or enterable building
- Animated/simulated trucks and rickshaws (static props)
- New image textures (reuse existing procedural textures)
- New music/SFX

---

## Step-by-Step Tasks

### Step 1: Baseline and branch
- **ACTION**: Run all 25 existing checkers and record baseline; confirm branch.
- **IMPLEMENT**: `for f in D:/tmp/check-*.js; do node "$f"; done` from repo root.
- **VALIDATE**: 25/25 green. Work on `feat/phase1-prototype` (or a new task branch).

### Step 2: White trim and brick materials
- **ACTION**: Add `plaster_white.tres` and `brick_red_large.tres`.
- **IMPLEMENT**: StandardMaterial3D pointing at `plaster_white.png` and `brick_red.png`
  (second with uv1_scale 4).
- **GOTCHA**: Keep `albedo_color` white; textures multiply by it.
- **VALIDATE**: `check-textures.js`, `check-material-wiring.js`.

### Step 3: Boundary wall + iron fence prop
- **ACTION**: Create `scenes/environment/urban_assets/boundary_wall.tscn` (4 m segment).
- **IMPLEMENT**: brick base BoxMesh 4×1.4×0.3, plaster_white cap 4×0.12×0.4, iron bars
  (thin BoxMesh/CylinderMesh, metal.tres) every 0.4 m, top rail.
- **GOTCHA**: Node3D root with mesh children (no StaticBody3D wrapper needed).
- **VALIDATE**: `check-tscn-integrity.js`, `check-material-wiring.js`.

### Step 4: Tree prop
- **ACTION**: Create `scenes/environment/urban_assets/tree.tscn`.
- **IMPLEMENT**: trunk CylinderMesh (plaster_beige), 3 foliage clusters (SphereMesh,
  vegetation.tres) at varying offsets/heights ~5–7 m.
- **VALIDATE**: scene loads, tscn integrity.

### Step 5: Arch veranda bay piece
- **ACTION**: Create `scenes/environment/pieces/arch_veranda_piece.tscn`.
- **IMPLEMENT**: two brick columns BoxMesh (0.35×3.2×0.35), arch made from 7 small
  BoxMesh voussoirs rotated on a semicircle, plaster_white band, brick wall behind.
- **GOTCHA**: No TorusMesh — keep to BoxMesh/CylinderMesh primitives already used.
- **VALIDATE**: `check-visibility.js` (sizes), `check-tscn-integrity.js`.

### Step 6: Truck prop
- **ACTION**: Create `scenes/vehicle/truck.tscn` (static Node3D).
- **IMPLEMENT**: cab BoxMesh (car.tres), cargo box (metal.tres), 6 wheel CylinderMesh
  (rotated), windscreen glass PlaneMesh Vector2. ~6.5 m long.
- **VALIDATE**: tscn integrity, material wiring.

### Step 7: Rickshaw prop
- **ACTION**: Create `scenes/vehicle/rickshaw.tscn` (static Node3D).
- **IMPLEMENT**: frame BoxMeshes, canopy fabric_white/fabric_maroon BoxMesh, 3 wheel
  CylinderMesh (metal.tres), seat.
- **VALIDATE**: tscn integrity.

### Step 8: Wide road variant
- **ACTION**: Create `scenes/environment/road_network/road_wide.tscn` from road_straight.
- **IMPLEMENT**: road PlaneMesh/BoxShape3D 14×20, sidewalks at ±8.0, curbs ±7.2,
  4 dashed centre segments, edge lines ±6.6, crosswalks.
- **GOTCHA**: PlaneMesh.size must be Vector2; BoxShape3D needs size; load_steps
  recalculation.
- **VALIDATE**: `check-visibility.js`, `check-tscn-integrity.js`.

### Step 9: Academic building landmark
- **ACTION**: Create `scenes/environment/landmarks/academic_building.tscn`.
- **IMPLEMENT**: long block ≈60 m × 11 m × 10 m on a StaticBody3D; 3 brick floor bands
  (split into 2 halves each to control UV scale), white cornice/plinth/string courses,
  ≥12 `arch_veranda_piece` instances on the road-facing facade across 3 floors,
  glass windows, roof slab + parapet, sized BoxShape3D collision.
- **GOTCHA**: keep scene node count sane (instance the arch piece); StaticBody3D needs a
  sized mesh inside the same scene.
- **VALIDATE**: checker Step 12 later; run scene-integrity checks now.

### Step 10: Shaheed Minar Road composite
- **ACTION**: Create `scenes/environment/landmarks/shaheed_minar_road.tscn`.
- **IMPLEMENT**: road_wide along the front (z = 0), building set back at z = −18,
  boundary_wall segments along z = −9 with a gate gap, 6 trees, 3 electric poles with
  2 cable spans, 2 trucks, 3 rickshaws, 4 NPCs, optional ScreenshotCamera Marker3D.
- **VALIDATE**: tscn integrity, visibility, material wiring.

### Step 11: Instance in open world + docs
- **ACTION**: Add ext_resource + instance to `open_world.tscn` at `Vector3(120, 0, 0)`;
  update `scenes/environment/landmarks/README.md`.
- **VALIDATE**: `check-tscn-integrity.js`; busted load_steps fixed.

### Step 12: Regression checker
- **ACTION**: Create `D:\tmp\check-shaheed-minar.js` (write RED first).
- **IMPLEMENT**: asserts files exist; brick + plaster_white used; ≥3 floor bands;
  arch bays ≥10; boundary wall + fence nodes; ≥5 trees; ≥3 poles + ≥2 cables;
  ≥1 truck, ≥2 rickshaws, ≥3 NPC instances; road width > 12 m; instanced in open_world.
- **VALIDATE**: RED before Phase 1–3, GREEN after.

### Step 13: Full suite + review
- **ACTION**: Run all 26 checkers; verify UIDs unique, load_steps correct, references
  resolve.
- **VALIDATE**: 26/26 green.

### Step 14: Commit checkpoints + report
- **ACTION**: `test:` checker commit, `feat:` scenes commit, `docs:` report commit.
- **IMPLEMENT**: write `.claude/PRPs/reports/shaheed-minar-road-report.md`; push branch.

---

## Testing Strategy

| Test | Expected |
|---|---|
| check-shaheed-minar.js | scene files exist, counts (arches, trees, poles, vehicles, NPCs), road width, open-world instance |
| Existing 25 checkers | all green (no regressions) |

## Validation Commands

```bash
for f in D:/tmp/check-*.js; do node "$f" || exit 1; done
node "D:\\tmp\\check-shaheed-minar.js"
```

## Acceptance Criteria

- [ ] All new scenes exist and load under static checks
- [ ] Red-brick 3-storey building with ≥10 arch veranda bays and white trim
- [ ] Boundary wall + iron fence + gate, ≥5 trees, ≥3 poles + cables
- [ ] Wide road (>12 m) with sidewalks/curbs/dashes; trucks, rickshaws, pedestrians
- [ ] Scene instanced in open_world; all 26 checkers pass
- [ ] Report written, branch pushed

## Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| No Godot runtime here | High | visual unverified | primitives + static checkers + report notes |
| Street View thumbnail 403 | High | layout from prompt only | ScreenshotCamera marker; user can fine-tune from screenshot |
| Checker traps (load_steps, sizes, StaticBody3D) | Medium | build breaks | run integrity/visibility checkers after each scene |
| UV stretch on 60 m facade | Medium | visual | brick_red_large with higher UV scale; split facade |
| Draw calls (arch × 3 floors) | Medium | performance | instance arch piece; bound node count (~150) |
| Placement overlap | Low | world conflicts | dedicated offset (120,0,0) |

## Notes

- The Street View thumbnail URL returns 403 to automated fetch; layout derived from the
  user's screenshot/prompt.
- Reuse existing textures — no new image generation required.
