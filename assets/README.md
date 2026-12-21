# Assets Directory

Place game assets here:

```
assets/
├── textures/     # PBR texture maps (albedo, normal, roughness, metallic, AO)
├── models/       # 3D models (GLTF, OBJ)
├── materials/    # Godot material files (.tres)
├── audio/        # SFX, music, ambience
└── fonts/        # Bangla and English fonts for UI
```

## Texture Guidelines (Phase 1 - Windows)

| Asset | Resolution | Format |
|-------|-----------|--------|
| Main buildings | 2048-4096 | PNG/TGA |
| Road materials | 2048-4096 | PNG/TGA |
| Player character | 4096 | PNG/TGA |
| Vehicles | 4096 | PNG/TGA |
| Small props | 1024-2048 | PNG/TGA |

Use Git LFS for large binary assets:
```
git lfs track "*.png"
git lfs track "*.tga"
git lfs track "*.glb"
git lfs track "*.gltf"
git lfs track "*.obj"
```

## Placeholder Assets

For Phase 1 prototype, the .tscn scene files reference placeholder resources.
Replace with actual assets as they are created in Blender/Krita/Material Maker.
