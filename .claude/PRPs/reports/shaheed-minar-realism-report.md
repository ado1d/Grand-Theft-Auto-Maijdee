# Implementation Report: Shaheed Minar Road — Realistic Building & Trees

## Summary

Rebuilt the Shaheed Minar Road academic building and the tree prop to match the
real Street View reference instead of the prototype look.

- **Building** — replaced the 4-identical-floors arch stack with a generated,
  reference-faithful 4-storey brick block: brick ground floor with white-framed
  windows, open verandas on floors 2–3 (brick piers, white lintels, balustrades),
  and an arched loggia on the top floor with white arch rings, brick spandrels
  and keystones. Dark recessed veranda interiors, white floor bands, parapet,
  cornice and roof stair heads. Geometry is merged per material (`BrickWork`,
  `Trims`, `Windows`, `Recess`) so the detail costs few draw calls.
- **Textures/materials** — new brick albedo + normal map, aged plaster, bark and
  leaf-cluster textures; new materials (`brick_wall`, `plaster_trim`,
  `window_dark`, `bark`).
- **Trees** — `tree.tscn` now builds a real broadleaf tree at runtime
  (`scripts/tree_foliage.gd`): tapered trunk and limbs plus a MultiMesh canopy
  of alpha-scissored leaf cards using `shaders/foliage.gdshader` (wind sway,
  backlight, per-leaf tint). Each tree instance has its own seed/size.
- **Tooling** — texture generator, building generator, and a screenshot
  capture script for iterating on the look.

## Files Changed

| File | Action |
|---|---|
| `assets/materials/brick_wall.tres` | CREATED |
| `assets/materials/plaster_trim.tres` | CREATED |
| `assets/materials/window_dark.tres` | CREATED |
| `assets/materials/bark.tres` | CREATED |
| `assets/textures/brick_wall.png`, `brick_wall_normal.png` | CREATED |
| `assets/textures/plaster_trim.png`, `bark.png`, `leaf_cluster.png` | CREATED |
| `shaders/foliage.gdshader`, `shaders/foliage.tres` | CREATED |
| `scripts/tree_foliage.gd` | CREATED |
| `scenes/environment/urban_assets/tree.tscn` | REPLACED |
| `scenes/environment/landmarks/academic_building.tscn` | REBUILT (generated) |
| `scenes/environment/landmarks/shaheed_minar_road.tscn` | UPDATED (tree seeds/sizes) |
| `scenes/environment/landmarks/README.md` | UPDATED |
| `tools/gen_landmark_textures.py` | CREATED |
| `tools/build_academic_building.gd` | CREATED |
| `tools/capture_landmark.gd` | CREATED |
| `tools/check-shaheed-minar.js` | CREATED (mirror of `D:/tmp` checker) |
| `.gitignore` | UPDATED (ignore `.shots/`) |

## Validation Results

| Check | Result | Notes |
|---|---|---|
| Godot import | Pass | `godot --headless --path . --import` |
| Building bake | Pass | `godot --headless --path . --script tools/build_academic_building.gd` |
| Visual render | Pass | `godot --path . --script tools/capture_landmark.gd` → 5 camera shots reviewed |
| Game headless run | Pass | `godot --headless --path . --quit-after 90` — no errors |
| Existing checkers | Pass | 25/25 |
| `check-shaheed-minar.js` | Pass | rewritten for the new building/tree architecture |

## Deviations from the previous landmark plan

- The old plan asked for ≥40 arch bays across all four floors. The reference
  building only has arches on the top floor, so arches now live there (20 bays)
  while floors 2–3 are rectangular veranda bays and the ground floor is a brick
  window wall — matching the Street View photo.
- The large white entrance pediment and gold trim were removed; the reference
  building has a flat facade, so the entrance is a modest flat canopy.
- `check-material-wiring.js` now also accepts `type="Material"` ext resources
  (Godot's generated scenes emit that type for `.tres` materials).

## Known follow-ups

- Roads, vehicles and props in the landmark are still the earlier primitive
  placeholders (explicitly out of scope for this pass).
- Tree canopies are procedural; fine-tuning leaf density/scale per tree can be
  done quickly via the exported properties.
