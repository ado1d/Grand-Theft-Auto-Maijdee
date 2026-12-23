# Humanoid character assets

## CesiumMan.glb

- Source: Khronos glTF Sample Assets — https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/CesiumMan
- Author: Cesium (Analytical Graphics, Inc.)
- License: **CC-BY 4.0** — https://creativecommons.org/licenses/by/4.0/
- Attribution: “CesiumMan” © Cesium, licensed under CC-BY 4.0.
- Usage: rigged humanoid with a single walk animation, imported by
  `scenes/characters/human_character.tscn` and used for the player and NPCs.

## Replacing with higher-quality models

Drop additional `.glb` files here and point `scenes/characters/human_character.tscn`
at them, or create additional character scenes. The `GltfCharacter` script:

- normalizes height to `target_height`
- plays the first animation clip, scaled by movement speed
- hides the procedural `Visuals` fallback when a model is present

Recommended export settings for better realism:
- Y-up, meters, origin at the feet
- a skeleton with a walk clip named `walk` (idle/run optional)
- height ≈ 1.75 m
