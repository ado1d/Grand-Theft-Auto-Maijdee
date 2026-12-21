# MAIJDÉE: OPEN WORLD

A compact, GTA-inspired open-world action game set in Maijdee, Noakhali, Bangladesh.

## Platform
- **Primary:** Windows PC (Forward+ renderer)
- **Target RAM:** 8 GB (6 GB minimum)
- **Engine:** Godot 4.x

## Project Structure

```
scenes/         # Godot scene files (.tscn)
scripts/        # GDScript gameplay logic
assets/         # Textures, models, materials (Git LFS)
shaders/        # Custom shader files
```

## Opening in Godot

1. Install Godot 4.x (https://godotengine.org)
2. Open Godot and select "Import Project"
3. Navigate to this folder and select `project.godot`
4. Open `scenes/main.tscn` to run the prototype

## Phase 1 Status

- [x] Project structure initialized
- [ ] Third-person player controller with camera
- [ ] Small Maijdee street scene with road + building
- [ ] PBR materials for asphalt, concrete, brick
- [ ] Motorcycle and vehicle (basic arcade physics)
- [ ] Windows KB/Mouse + gamepad input
- [ ] Day/night cycle
- [ ] Performance profiling on target hardware

## Development Roadmap

See `.claude/plans/maijdee-open-world.plan.md` for the full design document.

## License

All rights reserved.
