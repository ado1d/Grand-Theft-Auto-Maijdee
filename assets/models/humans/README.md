# Humanoid character assets

## pedestrian.glb / pedestrian_blue.glb / pedestrian_olive.glb

- User-supplied character models with three clothing variants (white/blue/olive kurta).
- Rigged humanoid, 1.75 m tall, with **Walk** and **Idle** animation clips.
- Materials: skin, kurta, trousers, hair, shoes (textures auto-extracted on import).
- License: supplied by the project owner — verify before public distribution.
- Wired through `scenes/characters/human_character.tscn`; `GltfCharacter` picks a
  variant deterministically from the NPC name, normalizes height, swaps the
  procedural fallback out, and switches Walk/Idle by movement speed.

## CesiumMan.glb (fallback / reference)

- Source: Khronos glTF Sample Assets — https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/CesiumMan
- Author: Cesium (Analytical Graphics, Inc.)
- License: **CC-BY 4.0** — https://creativecommons.org/licenses/by/4.0/
- Attribution: “CesiumMan” © Cesium, licensed under CC-BY 4.0.
- Kept as a licensing-clean fallback and as a comparison reference.

## Replacing or adding models

Drop a `.glb` here and either point `human_character.tscn` at it or add it to the
`variants` array. Export requirements: Y-up, meters, origin at the feet, one
skeleton, clips named `Walk` (required) and `Idle` (recommended), height ≈ 1.75 m.
