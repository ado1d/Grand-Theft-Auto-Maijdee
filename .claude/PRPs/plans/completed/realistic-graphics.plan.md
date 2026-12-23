# Plan: Realistic Graphics Pass — Textured Humans, Buildings, Roads & Atmosphere

## Summary

The screenshot shows the current game as untextured primitive boxes: NPCs are cubes with a
sphere head, buildings are flat grey slabs, and the road is a single dark plane. Realism must
come from three layers that are currently missing: (1) **surface detail** — albedo/roughness
textures on every material, (2) **silhouette detail** — rounded humanoid bodies, ledges, curbs,
awnings, roof clutter, and (3) **image quality** — sun shadows (now fixed), sky ambient, SSAO,
glow and color grading. This plan adds a procedural texture pipeline (generated seamless PNGs),
upgrades the material library and geometry, and adds validation checkers so the look cannot
silently regress.

## User Story

As a player, I want the streets, buildings and people to look believable, so that Maijdee feels
like a real open world instead of a box prototype.

## Problem → Solution

| Current | Target |
|---|---|
| Materials are flat `albedo_color` only | Every surface has albedo + roughness textures and tinting |
| NPCs are box torso/limbs + sphere head | Rounded capsule/cylinder body, hands/shoes, hair, eyes, textured clothes |
| One grey building, no facade detail | 3 building variants with textured facades, ledges, parapets, AC units |
| Single dark asphalt plane | Textured asphalt, raised sidewalks + curbs, worn markings, shoulders |
| No post-processing | SSAO, glow, light fog, color correction, tuned sun/sky |

## Metadata

- **Complexity**: Large
- **Source plan**: `.claude/PRPs/plans/maijdee-open-world-polish.plan.md` (tasks 1, 3, 6, 7, 13)
- **Estimated files**: 30+ (textures, materials, scenes, scripts, checkers)

---

## UX Design

### Before (screenshot evidence)
```
Untextured boxes: white/blue/yellow cubic NPCs, grey slab building,
flat near-black road, empty horizon, harsh ambient-only lighting.
```

### After
```
- NPCs: rounded humanoid silhouette, tinted textured clothing, hair, eyes, shoes
- Buildings: textured plaster/brick facades, ledges, parapet, AC units, awnings
- Roads: asphalt texture with wear, raised sidewalks with curbs, worn lane paint
- Image: sun shadows, sky ambient, SSAO contact shadows, subtle glow/fog, ACES grade
```

### Interaction Changes
Internal/visual change — controls, AI and physics are unchanged.

---

## Mandatory Reading

| Priority | File | Why |
|---|---|---|
| P0 | `scenes/npc/npc.tscn` | Current humanoid box rig to upgrade |
| P0 | `scripts/npc_visuals.gd` | Palette + walk cycle to extend with textured tints |
| P0 | `scenes/player/player.tscn` | Player must match the upgraded humanoid |
| P0 | `scenes/environment/building.tscn` | Current shophouse geometry |
| P0 | `scenes/environment/road_network/road_straight.tscn` | Road/markings structure |
| P0 | `assets/materials/*.tres` | Flat materials to texture |
| P1 | `assets/environment/environment.tres` | Post-processing configuration |
| P1 | `scenes/main.tscn` | Sun + WorldEnvironment wiring |
| P1 | `scenes/environment/zone/city_center.tscn`, `chunks/*.tscn` | Population for variants/props |
| P2 | `scripts/traffic_ai.gd`, `scripts/vehicle_physics.gd` | Vehicle materials/behavior untouched |

## External Documentation

| Topic | Source | Key takeaway |
|---|---|---|
| StandardMaterial3D | https://docs.godotengine.org/en/4.8/classes/class_standardmaterial3d.html | `albedo_texture`, `uv1_scale`, `roughness_texture`, `albedo_color` multiplies the texture (use as tint) |
| Environment | https://docs.godotengine.org/en/4.8/classes/class_environment.html | `ssao_enabled`, `glow_enabled`, `fog_enabled`, `adjustment_*` |
| Importing images | https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/importing_images.html | sRGB for albedo, disable sRGB for data maps, mipmaps on |
| CapsuleMesh/CylinderMesh | https://docs.godotengine.org/en/4.8/classes/class_capsulemesh.html | Rounded limb/torso geometry without GLTF |

## Patterns to Mirror

### MATERIAL WIRING (ext .tres, no inline StandardMaterial3D)
```gdscript
// SOURCE: scenes/environment/building.tscn
[ext_resource type="StandardMaterial3D" id="plaster_material" path="res://assets/materials/plaster.tres"]
[node name="GroundFloor" type="MeshInstance3D" parent="."]
mesh = SubResource("ground_mesh")
material_override = ExtResource("plaster_material")
```

### MATERIAL FORMAT
```gdscript
// SOURCE: assets/materials/asphalt.tres
[gd_resource type="StandardMaterial3D" load_steps=1 format=3 id="uid://asphalt-material"]
[resource]
albedo_color = Color(0.15, 0.15, 0.18, 1.0)
roughness = 0.9
metallic = 0.0
```

### PROCEDURAL VISUAL SCRIPT
```gdscript
// SOURCE: scripts/npc_visuals.gd
func _apply_palette() -> void:
    ...
    _set_material(_torso, shirt)
```
Extend this to tint textured materials instead of creating flat ones.

### TEXTURE GENERATION (Code Mode)
```
tools.generate_image({
  prompt: "seamless tileable asphalt texture, top-down flat, no perspective, worn dark grey with cracks, photoreal, 1024",
  aspect: "1:1", resolution: "1K",
  path: "assets/textures/asphalt_worn.png"
})
```

### CHECKER PATTERN
```js
// SOURCE: D:\tmp\check-npc-building-detail.js
const b = fs.readFileSync('scenes/environment/building.tscn','utf8');
if (!/plaster\.tres/.test(b)) fail(...);
```

---

## Files to Change

| File | Action | Justification |
|---|---|---|
| `assets/textures/*.png` | CREATE | Seamless albedo textures (asphalt, plaster, brick, concrete, roof, fabric×4, skin, hair, rust, sidewalk) |
| `assets/materials/asphalt.tres` etc. | UPDATE | Add `albedo_texture`, `uv1_scale`, tuned roughness/metallic |
| `assets/materials/fabric_*.tres`, `skin.tres`, `hair.tres`, `sidewalk.tres` | CREATE | New NPC/road materials |
| `scenes/npc/npc.tscn` | UPDATE | Rounded torso/limbs, hands, shoes, hair, eyes |
| `scenes/player/player.tscn` | UPDATE | Same rig as NPC |
| `scripts/npc_visuals.gd` | UPDATE | Tint textured materials; cache new parts |
| `scenes/environment/building.tscn` | UPDATE | Textured facades, ledges, parapet, AC units |
| `scenes/environment/buildings/residential_building.tscn`, `office_building.tscn` | CREATE | Variant facades |
| `scenes/environment/road_network/*.tscn` | UPDATE | Sidewalk + curb geometry, textured asphalt/markings |
| `assets/environment/environment.tres` | UPDATE | SSAO, glow, fog, adjustments |
| `scenes/environment/urban_assets/*.tscn` | UPDATE | Textures for poles, stalls, tanks, signs; cable runs |
| `scenes/environment/zone/*.tscn`, `chunks/*.tscn` | UPDATE | Use building variants, more props |
| `D:\tmp\check-textures.js`, `D:\tmp\check-graphics.js` | CREATE | Regression checkers |

## NOT Building

- GLTF character pipeline in this pass (see optional Task 10 — requires user-supplied CC0 models)
- Ray tracing / SDFGI (Intel Iris Xe budget)
- High-poly sculpted models or 4K textures (keep ≤1K, 2K only for hero facades)
- Weather animation, wet-road shader rework
- Skeletal animation, foot IK

---

## Step-by-Step Tasks

### Task 1: Generate the texture set
- ACTION: Create seamless albedo textures under `assets/textures/`.
- IMPLEMENT (1024×1024 unless noted):
  - `asphalt_worn.png` — dark grey asphalt, fine aggregate, cracks, oil stains, seamless
  - `sidewalk_concrete.png` — light grey paving with joint lines
  - `plaster_white.png` — off-white weathered plaster, stains at edges
  - `plaster_beige.png` — warm beige plaster
  - `brick_red.png` — red-brown brick courses with mortar
  - `concrete_panel.png` — grey precast concrete with seams
  - `roof_concrete.png` — weathered rooftop concrete, water stains
  - `metal_rust.png` — galvanised metal with rust streaks
  - `fabric_white.png`, `fabric_blue.png`, `fabric_maroon.png`, `fabric_mustard.png` (512×512) — plain woven cotton
  - `skin_medium.png` (512×512) — subtle skin tone variation
  - `hair_black.png` (512×512) — dark hair strands
- Use `tools.generate_image` with "seamless tileable … top-down flat, no perspective, photoreal" and `aspect: "1:1"`.
- GOTCHA: generated images are not guaranteed seamless; keep UV scales low (2–4) so seams sit outside view; prefer matte textures.
- VALIDATE: all files exist and are ≥512 px; no image is >2K.

### Task 2: Upgrade the material library
- ACTION: Wire textures into materials; add new ones.
- IMPLEMENT:
  - asphalt: `albedo_texture = asphalt_worn`, `uv1_scale = Vector3(3,3,3)`, roughness 0.92
  - sidewalk: new `sidewalk.tres` (sidewalk_concrete, uv1_scale 2, roughness 0.9)
  - plaster: `plaster.tres` → plaster_white; new `plaster_beige.tres`
  - brick: brick_red, uv1_scale 2
  - concrete: concrete_panel
  - roof: roof_concrete
  - metal: metal_rust
  - glass: keep tint + roughness 0.1, add `albedo_texture` glass grime (optional)
  - new: `fabric_white/blue/maroon/mustard.tres`, `skin.tres`, `hair.tres` (albedo_texture, roughness 0.8–0.95)
- MIRROR: MATERIAL FORMAT above.
- GOTCHA: `albedo_color` multiplies the texture — keep it white (1,1,1,1) unless tinting; set `uv1_scale` per surface size to avoid stretching on non-uniform boxes.
- VALIDATE: every `albedo_texture` points to an existing PNG (new checker).

### Task 3: NPC realism v2 (rounded humanoid)
- ACTION: Rebuild `npc.tscn` (and `player.tscn`) body with rounded primitives.
- IMPLEMENT:
  - Torso: `CapsuleMesh` (radius 0.22, height 0.66) instead of BoxMesh
  - Neck: `CylinderMesh` (r 0.06, h 0.08)
  - Head: `SphereMesh` (r 0.15) + hair cap (SphereMesh scaled 1.05, cut by offset; or a slightly larger sphere positioned up/back)
  - Arms/legs: `CylinderMesh` tapered (`top_radius`/`bottom_radius`)
  - Hands: small BoxMesh; Shoes: BoxMesh (0.14×0.08×0.24)
  - Eyes: two tiny SphereMesh (r 0.02, dark material) at face level
  - Collar: thin BoxMesh strip on torso front
- GOTCHA: pivots must stay at shoulder (y≈1.42) and hip (y≈0.82) so `npc_visuals.gd` swing still works; keep geometry inside the capsule collider.
- VALIDATE: all parts present, walk cycle still animates, checker passes.

### Task 4: Textured NPC materials + variation
- ACTION: Update `npc_visuals.gd` to apply textured fabric/skin materials with per-NPC tint.
- IMPLEMENT:
  - Preload fabric/skin/hair materials; for each NPC pick shirt fabric (by name hash), set `albedo_color` to the palette tint, assign to torso/arms
  - Trousers: dark fabric with tint
  - Skin material for head/hands; hair material for hair cap + optional moustache strip
  - Police: navy tint + cap (CylinderMesh) + dark trousers
- GOTCHA: duplicating a Material resource per NPC is required for per-NPC tint (`.duplicate()`), otherwise all NPCs share one tint.
- VALIDATE: 3 different NPCs show different shirt colours; materials reference textures.

### Task 5: Building variants + facade detail
- ACTION: Extend `building.tscn`; add two variants.
- IMPLEMENT:
  - Shophouse: keep geometry, swap materials to textured plaster/awning/sign; add floor ledge boxes (4.2×0.12×4.2) at each floor line; parapet lip on roof; 2 AC unit boxes on facades; ground-floor shutter (BoxMesh with metal_rust)
  - `residential_building.tscn`: 2-storey brick, balcony (BoxMesh floor + railing bars via thin Cylinders), tin roof (roof material)
  - `office_building.tscn`: 4-storey concrete panel, vertical window strips, rooftop stair box
  - Update chunks to use variants: residential chunk → residential_building; institutional → office_building
- GOTCHA: keep footprints ≤4×4 and heights ≤12 m to preserve zone spacing; keep `StaticBody3D` + sized mesh per checker.
- VALIDATE: tscn integrity + material wiring + static body mesh checks.

### Task 6: Road realism v2
- ACTION: Add sidewalks/curbs and textured surfaces.
- IMPLEMENT:
  - `road_straight.tscn`: asphalt texture; add left/right sidewalk BoxMesh (1.4×0.15×20) at x=±5.4 with sidewalk material; curb strip (0.15×0.18×20) at x=±4.7; worn marking texture (or keep emissive materials)
  - `road_curve.tscn`: sidewalk arc approximated by two boxes; keep guardrail
  - `road_intersection.tscn`: sidewalk corner boxes; keep crosswalks/turn arrows
  - Add `road_shoulder` dirt strips (mud material) adjoining the sidewalk
- GOTCHA: sidewalk top must sit 0.15 above road to read as a curb; keep colliders flush to avoid player snagging (use 0.12 step height < 0.3 player step).
- VALIDATE: road scenes load, markings/crosswalks intact.

### Task 7: Atmosphere & post-processing
- ACTION: Upgrade `environment.tres` and the sun.
- IMPLEMENT:
  - `ssao_enabled = true`, `ssao_radius = 1.2`, `ssao_intensity = 1.6`
  - `glow_enabled = true`, `glow_intensity = 0.35`, `glow_bloom = 0.05`
  - `fog_enabled = true`, `fog_light_color = Color(0.72,0.76,0.8)`, `fog_density = 0.008`
  - `adjustment_enabled = true`, `adjustment_contrast = 1.05`, `adjustment_saturation = 1.08`
  - Sun: `shadow_blur = 1.2`, `shadow_bias = 0.04`, keep `directional_shadow_max_distance = 150`
- GOTCHA: SSAO on Intel Iris Xe costs ~1–2 ms at 1080p; keep radius small and disable if FPS drops.
- VALIDATE: environment.tres loads; graphics checker asserts flags.

### Task 8: Urban props texture + cable runs
- ACTION: Texture poles/stalls/tanks/signs; add overhead cables.
- IMPLEMENT:
  - Apply metal_rust to electric poles and water tanks, plaster/brick to stalls, painted sign greens
  - Add 2–3 cable spans per zone: thin `CylinderMesh` (r 0.015) between pole tops, slight sag by rotation
- GOTCHA: cables must not collide (no collider) and should be `MeshInstance3D` only.
- VALIDATE: zone scenes load; props textured.

### Task 9: Validation tooling
- ACTION: Add two checkers.
- IMPLEMENT `D:\tmp\check-textures.js`:
  - every `albedo_texture = ExtResource(...)` in `assets/materials/*.tres` resolves to an existing file
  - referenced PNGs are ≥512 px (decode via `Image`? use size header parse or skip)
  - `assets/textures` exists and has ≥10 PNGs
- IMPLEMENT `D:\tmp\check-graphics.js`:
  - `environment.tres` has `ssao_enabled = true`, `glow_enabled = true`, `fog_enabled = true`
  - `npc.tscn` uses `CapsuleMesh` + `CylinderMesh` (no box-only torso)
  - `road_straight.tscn` contains sidewalk/curb nodes
  - `building.tscn` references ≥2 textured materials
- GOTCHA: keep checks resilient to Godot's attribute-order variation.
- VALIDATE: run checkers RED before implementation, GREEN after.

### Task 10: (Optional, gated) GLTF human intake
- ACTION: If CC0 GLTF humans are supplied under `assets/models/humans/`, swap NPC/player mesh.
- IMPLEMENT: import `.glb`, replace Visuals with the model, keep `npc_visuals.gd` disabled for that path, set AnimationTree `anim_player` so `PlayerAnimSync`/`AnimationSync` build states (already guarded).
- GOTCHA: requires animation clip names idle/walk/run to match our state names; otherwise map them in the AnimationTree.
- VALIDATE: manual; not part of the static gate.

---

## Testing Strategy

| Test | Input | Expected | Edge case |
|---|---|---|---|
| Texture presence | material library scan | every albedo_texture resolves | missing texture |
| NPC rig | npc.tscn parse | capsule torso + cylinder limbs + details | part renamed |
| Road layers | road_straight.tscn parse | sidewalk + curb nodes present | duplicate node names |
| Graphics flags | environment.tres | ssao/glow/fog true | property typo |
| Runtime (manual) | F5 | textured, shadowed scene; ≥30 FPS | Intel Iris Xe |

### Edge Cases
- [ ] Texture seams visible on large planes → reduce `uv1_scale`
- [ ] NPC tint shared across instances → `.duplicate()` material
- [ ] Sidewalk collider snags player → curb ≤0.12 m
- [ ] SSAO/glow too heavy → lower settings on integrated GPU
- [ ] Generated texture with perspective → regenerate with "top-down flat"

## Validation Commands

```bash
# existing suite (19 checkers) plus:
node "D:\\tmp\\check-textures.js"
node "D:\\tmp\\check-graphics.js"
```
EXPECT: all pass.

## Acceptance Criteria
- [ ] ≥10 seamless textures in `assets/textures`
- [ ] All materials reference textures; no flat-only materials
- [ ] NPCs are rounded, textured, colour-varied humanoids (no cube bodies)
- [ ] Buildings have textured facades + ledges/parapets/AC units; 3 variants exist
- [ ] Roads have textured asphalt, sidewalks, curbs, worn markings
- [ ] Environment has SSAO/glow/fog/grade; sun casts shadows
- [ ] 21 checkers pass; worktree clean

## Risks
| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Generated textures not seamless | High | Visible seams | low uv scale, matte patterns, blur borders |
| Intel Iris Xe frame cost (SSAO/glow/textures) | Medium | <30 FPS | 512–1K textures, small SSAO radius, disable glow if needed |
| UV stretching on boxes | High | Distorted facades | per-surface `uv1_scale`, triplanar for boxes |
| Texture memory (16 materials × 1K) | Medium | RAM pressure | share textures across materials, mipmaps |
| No runtime verification here | High | visual regressions unproven | static checkers + user screenshot loop |

## Notes
- Do textures first (Task 1–2); they give ~70% of perceived realism for ~20% of effort.
- Then NPC rig (Tasks 3–4) because the screenshot shows cubic NPCs as the worst offender.
- Building variants and road layers next, atmosphere last.
- The optional GLTF task is the path to true realism for humans; procedural humanoids are the fallback that always works.
