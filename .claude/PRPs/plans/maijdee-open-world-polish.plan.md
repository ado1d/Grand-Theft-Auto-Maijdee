# Plan: MAIJDÉE Open World Polish — Real Human Models, Buildings, Roads, and Smooth Movement

## Summary

This plan addresses the core gameplay experience gaps in the current MAIJDÉE prototype to make it feel like a "real open world": (1) replace the placeholder Sprite3D player with a real animated human character model, (2) upgrade building pieces from simple BoxMesh to modular PBR buildings with proper materials, (3) enhance road network with realistic markings, signage, and traffic flow, (4) implement proper NPC humanoid models with animation trees and smooth movement, (5) refine player and vehicle movement for smooth, responsive controls. The plan builds on existing Phase 1–4 infrastructure (chunk streaming, NPC state machine, traffic AI, day/night cycle).

## User Story

As a **player exploring Maijdee**, I want **realistic human models, buildings, roads, and smooth movement for both myself and NPCs**, so that **the game feels like a genuine open-world experience rather than a prototype with placeholder assets**.

## Problem → Solution

| Current State | Desired State |
|---|---|
| Player is a Sprite3D with procedural texture | Player is a real GLTF human model with AnimationTree, idle/walk/run/sprint/jump animations, proper collision capsule |
| NPCs are simple BoxMesh capsules with basic movement | NPCs are GLTF humanoid models with AnimationTree, full state machine (idle/walk/work/talk/flee/fight), smooth navigation with obstacle avoidance |
| Buildings are single BoxMesh with concrete material | Modular building system: wall/roof/window/door pieces, PBR materials, LOD variants, enterable interiors for key buildings |
| Roads are basic PlaneMesh with asphalt shader | Road network with lane markings, crosswalks, speed bumps, traffic signs, proper intersection geometry, dynamic traffic flow |
| Movement feels "floaty" — instant acceleration, no momentum | Smooth acceleration/deceleration, proper gravity, step height, slope sliding, vehicle physics with weight transfer |

## Metadata

- **Complexity**: Large (cross-cutting: player, NPC, buildings, roads, materials, animations)
- **Source PRD**: `.claude/PRPs/plans/completed/maijdee-open-world.plan.md` (Phases 1–4)
- **PRD Phase**: Phase 2 (Environment Pipeline) + Phase 3 (Open-World Map) + Phase 4 (Living City) integration
- **Estimated Files**: 40+ (scenes, scripts, materials, models, shaders, animations)

---

## UX Design

### Before
```
┌─────────────────────────────────────────────────────────────┐
│  Current Prototype Experience                                │
│  ─────────────────────────────────────────────────────────  │
│  • Player: White capsule sprite, slides on ground           │
│  • NPCs: Gray boxes that glide along waypoints              │
│  • Buildings: White cubes with flat concrete color          │
│  • Roads: Flat asphalt plane, no markings                   │
│  • Movement: Instant speed, no weight, clips through walls  │
│  • Vehicles: Arcade physics, no suspension visual feedback  │
└─────────────────────────────────────────────────────────────┘
```

### After
```
┌─────────────────────────────────────────────────────────────┐
│  Polished Open World Experience                              │
│  ─────────────────────────────────────────────────────────  │
│  • Player: Real human model, animated (idle/walk/run/jump), │
│    proper collision, foot IK, camera shake on sprint        │
│  • NPCs: Diverse human models, animated per state,          │
│    obstacle avoidance, foot placement on slopes             │
│  • Buildings: Modular PBR structures, LODs, enterable       │
│    interiors for landmarks, proper scale                    │
│  • Roads: Marked lanes, crosswalks, signs, speed bumps,     │
│    traffic flowing realistically with AI                    │
│  • Movement: Momentum-based, slope-aware, step height,      │
│    vehicles with suspension, drift, weight transfer         │
└─────────────────────────────────────────────────────────────┘
```

### Interaction Changes

| Touchpoint | Before | After | Notes |
|---|---|---|---|
| Player movement | Instant velocity, no animation | Smooth acceleration, AnimationTree blends, foot IK | InputHandler unchanged |
| NPC movement | Direct waypoint following | NavigationAgent3D with avoidance, animated | PedestrianAI extends NpcBase |
| Vehicle driving | Arcade force application | Wheel suspension, engine RPM, drift, handbrake | VehicleController extends VehicleBody3D |
| Building interaction | None | Enterable interiors (landmarks), doors open | Area3D triggers |
| Road navigation | None | Traffic follows lanes, obeys signs | TrafficAI assigns routes |

---

## Mandatory Reading

Files that MUST be read before implementing:

| Priority | File | Lines | Why |
|---|---|---|---|
| P0 (critical) | `scripts/player_controller.gd` | 1-154 | Core player movement patterns, lerp-based smoothing, vehicle enter/exit |
| P0 (critical) | `scripts/vehicle_controller.gd` | 1-81 | Arcade vehicle physics, wheel setup, drift factor |
| P0 (critical) | `scripts/pedestrian_ai.gd` | 1-33 | NPC state machine, waypoint movement |
| P0 (critical) | `scripts/npc_base.gd` | 1-90 | NPC state enum, health, waypoint system |
| P0 (critical) | `scripts/third_person_camera.gd` | 1-94 | Orbital camera, collision avoidance, gamepad support |
| P0 (critical) | `scripts/input_handler.gd` | 1-135 | Unified KB/Mouse + gamepad input, just-pressed tracking |
| P0 (critical) | `scenes/player/player.tscn` | 1-28 | Player scene structure: CharacterBody3D, Sprite3D, CameraMount |
| P0 (critical) | `scenes/vehicle/car.tscn` | 1-32 | VehicleBody3D with VehicleWheel3D setup |
| P0 (critical) | `scenes/vehicle/motorcycle.tscn` | 1-32 | VehicleBody3D with 2 wheels |
| P0 (critical) | `scenes/npc/npc.tscn` | 1-18 | Current NPC: CharacterBody3D + PedestrianAI + BoxMesh |
| P0 (critical) | `scenes/environment/building.tscn` | 1-23 | Building scene structure: StaticBody3D + BoxMesh + material |
| P0 (critical) | `scenes/environment/road_network/*.tscn` | all | Road pieces: straight, curve, intersection, markings |
| P0 (critical) | `scripts/traffic_ai.gd` | 1-55 | Vehicle spawning, route assignment, waypoint following |
| P1 (important) | `scripts/environment_streaming_enhanced.gd` | 1-102 | Chunk loading, zone determination, LOD integration |
| P1 (important) | `scripts/lod_manager.gd` | 1-59 | LOD distance switching for models |
| P1 (important) | `assets/materials/*.tres` | all | PBR material definitions for surfaces |
| P1 (important) | `shaders/asphalt.shader` | 1-18 | Wet road shader with roughness/metallic toggle |
| P2 (reference) | `scenes/environment/zone/city_center.tscn` | 1-51 | Zone composition: roads, buildings, landmarks, NPCs |
| P2 (reference) | `scenes/environment/zone/open_world.tscn` | 1-19 | Zone hierarchy: CityCenter, Outskirts, Residential, Institutional |
| P2 (reference) | `scripts/world_time.gd` | 1-72 | Day/night cycle, streetlight control, sky color |
| P2 (reference) | `scripts/npc_routines.gd` | 1-65 | Time-based NPC state scheduling |
| P2 (reference) | `scripts/npc_data.gd` | 1-18 | NPC data dictionary, create_instance factory |

---

## External Documentation

| Topic | Source | Key Takeaway |
|---|---|---|
| Godot 4.8 CharacterBody3D | https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html | move_and_slide(), is_on_floor(), step_height, slope_angle |
| Godot 4.8 AnimationTree | https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html | StateMachine, BlendSpace1D, BlendSpace2D for locomotion |
| Godot 4.8 VehicleBody3D | https://docs.godotengine.org/en/stable/classes/class_vehiclebody3d.html | engine_force, steering, brake, wheel setup |
| Godot 4.8 NavigationAgent3D | https://docs.godotengine.org/en/stable/classes/class_navigationagent3d.html | Pathfinding with obstacle avoidance for NPCs |
| Godot 4.8 GLTF Import | https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes.html | Animation import, bone mapping, root motion |
| Godot 4.8 StandardMaterial3D | https://docs.godotengine.org/en/stable/classes/class_standardmaterial3d.html | PBR workflow: albedo, normal, roughness, metallic, ORM |
| Kenney.nl / Mixamo / Sketchfab | https://kenney.nl/assets | Free human models with animations for prototyping |

---

## Patterns to Mirror

### NAMING_CONVENTION
```gdscript
// SOURCE: scripts/player_controller.gd:7-22
@export var walk_speed: float = 4.0
@export var sprint_speed: float = 7.0
@export var jump_velocity: float = 6.0
@export var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_sprinting: bool = false
var input_handler: InputHandler = null
// PascalCase for class_name, snake_case for vars, _ prefix for internal
```

### ERROR_HANDLING
```gdscript
// SOURCE: scripts/main.gd:16-19
func _ready() -> void:
    input_handler = get_node_or_null("/root/Main/InputHandler") as InputHandler
    if input_handler == null:
        push_error("InputHandler node not found in the main scene")
```

### LOGGING_PATTERN
```gdscript
// SOURCE: scripts/main.gd:62
print("MAIJDÉE: OPEN WORLD - Phase 1 Prototype initialized")
// Use print() for debug, push_error() for critical failures
```

### STATE_MACHINE_PATTERN
```gdscript
// SOURCE: scripts/npc_base.gd:8-17, 26-56
enum NpcState {
    IDLE, WALKING, WORKING, TALKING, INVESTIGATING, FLEEING, FIGHTING, RETURNING
}

func set_state(new_state: int) -> void:
    if not is_alive or new_state == state:
        return
    state = new_state

func set_walking() -> void:
    set_state(NpcState.WALKING)
```

### VEHICLE_PHYSICS_PATTERN
```gdscript
// SOURCE: scripts/vehicle_controller.gd:35-62
func _physics_process(delta: float) -> void:
    if driver == null:
        engine_force = lerp(engine_force, 0.0, acceleration * delta * 0.5)
        steering = lerp(steering, 0.0, acceleration * delta)
        return
    var move_vector = input_handler.get_movement_vector()
    if move_vector.y > 0:
        engine_force = lerp(engine_force, max_speed * 100, acceleration * delta)
    # ... brake, steering with lerp smoothing
```

### CAMERA_PATTERN
```gdscript
// SOURCE: scripts/third_person_camera.gd:64-91
func _process(delta: float) -> void:
    # Smooth distance interpolation
    current_distance = lerp(current_distance, desired_distance, smooth_speed * delta)
    # Calculate camera position with yaw/pitch
    var direction = Vector3(sin(deg_to_rad(current_yaw)) * cos(deg_to_rad(current_pitch)), ...)
    # Raycast collision avoidance
    # Smooth position interpolation
    global_position = global_position.lerp(desired_position, smooth_speed * delta)
```

### MATERIAL_WIRING_PATTERN
```gdscript
// SOURCE: scenes/environment/building.tscn:15-17
[node name="MeshInstance3D" type="MeshInstance3D" parent="."]
mesh = SubResource("building_mesh")
material_override = ExtResource("building_material")
// materials/asphalt.tres referenced via ExtResource in .tscn
```

### CHUNK_STREAMING_PATTERN
```gdscript
// SOURCE: scripts/environment_streaming_enhanced.gd:55-76
func _load_chunk(chunk_x: int, chunk_z: int) -> void:
    var key = "%d_%d" % [chunk_x, chunk_z]
    var origin = Vector3(chunk_x * chunk_size, 0, chunk_z * chunk_size)
    var zone = _get_zone_type(chunk_x, chunk_z)
    var chunk_instance = _chunk_scenes[zone].instantiate()
    add_child(chunk_instance)
    chunk_instance.global_position = origin
```

---

## Files to Change

| File | Action | Justification |
|---|---|---|
| `scenes/player/player.tscn` | UPDATE | Replace Sprite3D with GLTF human model (MeshInstance3D + AnimationPlayer/AnimationTree), add proper collision capsule, foot IK setup |
| `scripts/player_controller.gd` | UPDATE | Integrate AnimationTree locomotion, foot IK, step height, slope sliding, momentum-based movement |
| `scenes/npc/npc.tscn` | UPDATE | Replace BoxMesh with GLTF humanoid, add AnimationTree, NavigationAgent3D, obstacle avoidance |
| `scripts/pedestrian_ai.gd` | UPDATE | Replace direct waypoint movement with NavigationAgent3D, AnimationTree state blending, obstacle avoidance |
| `scripts/npc_base.gd` | UPDATE | Add AnimationTree reference, animation state sync, foot IK support |
| `scripts/traffic_ai.gd` | UPDATE | Lane-based routing, traffic light obedience, proper VehicleBody3D control |
| `scenes/environment/building.tscn` | UPDATE | Modular pieces: wall, roof, window, door as separate MeshInstance3D with PBR materials |
| `scenes/environment/road_network/road_straight.tscn` | UPDATE | Add lane markings, crosswalks, proper UV mapping for asphalt shader |
| `scenes/environment/road_network/road_intersection.tscn` | UPDATE | Traffic light meshes, crosswalk markings, proper turn lanes |
| `scenes/environment/road_network/road_curve.tscn` | UPDATE | Banked curves, proper superelevation, guardrails |
| `assets/materials/road_markings.tres` | CREATE | StandardMaterial3D for white/yellow lane lines, crosswalks |
| `assets/materials/building_*/.tres` | CREATE | PBR materials for brick, concrete, glass, metal, roof variants |
| `assets/models/player/` | CREATE | GLTF human model with animations (idle, walk, run, sprint, jump, enter/exit vehicle) |
| `assets/models/npc/` | CREATE | GLTF humanoid models with animation sets per NPC type |
| `assets/models/buildings/` | CREATE | Modular building pieces (wall, corner, window, door, roof) with LOD variants |
| `assets/models/vehicles/` | CREATE | GLTF car/motorcycle with wheel meshes, suspension bones |
| `shaders/road_markings.shader` | CREATE | Shader for lane lines with distance fade, wet look |
| `scripts/animation_sync.gd` | CREATE | Helper to sync AnimationTree states with NpcState enum |
| `scripts/foot_ik.gd` | CREATE | Foot IK solver for uneven terrain, steps, slopes |
| `scripts/vehicle_physics.gd` | CREATE | Enhanced vehicle: suspension, RPM, gear shifting, drift, handbrake |
| `scripts/navigation_avoidance.gd` | CREATE | NavigationAgent3D setup with dynamic obstacle avoidance |
| `scripts/player_anim_sync.gd` | CREATE | Player AnimationTree state machine: idle/walk/run/sprint/jump/vehicle |
| `scenes/camera/camera.tscn` | UPDATE | Add camera shake on sprint/impact, FOV change on speed |
| `scripts/third_person_camera.gd` | UPDATE | Sprint FOV lerp, collision margin adjustment, shake effect |
| `scenes/environment/urban_assets/*.tscn` | UPDATE | Add proper PBR materials, LOD variants |
| `scenes/environment/landmarks/*.tscn` | UPDATE | Enterable interiors for key landmarks (bus terminal, market) |
| `scripts/door_interaction.gd` | CREATE | Area3D trigger for automatic door opening |
| `scripts/interior_streaming.gd` | CREATE | Load/unload building interiors based on player proximity |
| `scenes/environment/zone/*.tscn` | UPDATE | Populate with new modular buildings, proper road network, traffic routes |
| `scripts/npc_routines.gd` | UPDATE | Schedule NPCs to use NavigationAgent3D paths, building entry/exit |
| `scripts/shop_interaction.gd` | UPDATE | Interact with animated shopkeeper NPCs, UI for shop UI |

## NOT Building

- Multiplayer networking
- Massive city maps (>2 km²) — stay within 1–2 km² MVP scope
- LLM-driven NPC dialogue — keep scripted interactions
- Destructible buildings/vehicles
- Realistic vehicle simulation (keep arcade with visual polish)
- Full interior simulation for all buildings (only key landmarks)
- Real-time global illumination / ray tracing
- Complex police simulation beyond patrol + wanted
- Character customization / clothing system
- Weather beyond clear/cloudy/light rain

---

## Step-by-Step Tasks

### Task 1: Player GLTF Model + AnimationTree Setup
- **ACTION**: Create/replace player model with GLTF human, add AnimationTree
- **IMPLEMENT**: 
  - Import `assets/models/player/player.glb` with animations: idle, walk, run, sprint, jump_start, jump_loop, jump_land, enter_vehicle, exit_vehicle
  - In `player.tscn`: Replace Sprite3D with MeshInstance3D (GLTF), add AnimationTree resource with AnimationNodeStateMachine
  - States: Idle → BlendSpace1D (Walk/Run/Sprint) → Jump → VehicleEnter/VehicleExit
  - Parameters: `speed` (float, 0-10), `is_in_air` (bool), `is_in_vehicle` (bool)
- **MIRROR**: AnimationTree state machine pattern (like Godot demo), GLTF import with bone mapping
- **IMPORTS**: `AnimationTree`, `AnimationNodeStateMachine`, `AnimationNodeBlendSpace1D`
- **GOTCHA**: Godot 4.8 requires animations imported with "Loop" unchecked for one-shots (jump); root motion must be disabled for script-controlled movement
- **VALIDATE**: Player animates smoothly at all speeds, transitions are blendable, no popping

### Task 2: Player Movement Polish (Momentum, Slope, Step)
- **ACTION**: Update `player_controller.gd` with smooth physics
- **IMPLEMENT**:
  - Add `step_height = 0.3` (CharacterBody3D property) for stairs
  - Add `floor_max_angle = 45.0` (degrees) for slope limit
  - Replace instant lerp acceleration with momentum: `velocity = velocity.lerp(target_velocity, acceleration * delta)` on XZ, keep Y for gravity/jump
  - Add slope sliding: if `is_on_floor()` and floor angle > max, slide along floor normal
  - Add coyote time (0.1s) for jump after leaving ground
  - Add jump buffer (0.15s) for input before landing
  - Sync AnimationTree `speed` parameter with actual velocity.length()
  - Trigger jump animation on jump, landing animation on `is_on_floor()` after air
- **MIRROR**: `lerp()` smoothing pattern from current code, `is_on_floor()` usage
- **IMPORTS**: `AnimationTree` (get_node), `deg_to_rad`, `rad_to_deg`
- **GOTCHA**: `move_and_slide()` must be called AFTER velocity modification; `velocity.y` must include gravity every frame
- **VALIDATE**: Player walks up stairs, slides on steep slopes, jump feels responsive, animations sync

### Task 3: NPC GLTF Models + NavigationAgent3D
- **ACTION**: Replace NPC BoxMesh with GLTF humanoid, add NavigationAgent3D
- **IMPLEMENT**:
  - Import `assets/models/npc/pedestrian.glb` with animations: idle, walk, run, talk, flee, fight, interact
  - In `npc.tscn`: CharacterBody3D root + MeshInstance3D (GLTF) + AnimationTree + NavigationAgent3D + CollisionShape3D (CapsuleShape3D)
  - AnimationTree: StateMachine with Idle, Walk, Run, Talk, Flee, Fight, Interact
  - NavigationAgent3D: `target_desired_distance = 1.0`, `path_desired_distance = 0.5`, `avoidance_enabled = true`
  - Add obstacle avoidance layers: NPCs avoid each other (layer 2), environment (layer 1)
- **MIRROR**: `pedestrian_ai.gd` state machine, `NavigationAgent3D` Godot 4 patterns
- **IMPORTS**: `NavigationAgent3D`, `AnimationTree`, `NavigationServer3D`
- **GOTCHA**: NavigationAgent3D requires NavigationRegion3D in scene; set `parse_navigation_mesh = true` on environment chunks
- **VALIDATE**: NPCs navigate around obstacles, avoid each other, animations match state

### Task 4: PedestrianAI + Navigation + Animation Sync
- **ACTION**: Rewrite `pedestrian_ai.gd` to use NavigationAgent3D and AnimationTree
- **IMPLEMENT**:
  - Replace `_move_toward_waypoint()` with `navigation_agent.get_next_path_position()`
  - `func _physics_process(delta):` call `navigation_agent.get_next_path_position()` → set velocity toward it
  - Sync AnimationTree: `travel("Walk")`/`travel("Run")`/`travel("Idle")` based on speed
  - Add `set_waypoint(target)` → `navigation_agent.target_position = target`
  - Obstacle avoidance: NavigationAgent3D handles this automatically if `avoidance_enabled = true`
  - State-specific animations: FLEE → Run fast, FIGHT → Fight anim, TALK → Talk anim
  - Foot IK: raycast from feet down, adjust bone positions for ground contact
- **MIRROR**: Current `pedestrian_ai.gd:9-18` waypoint movement, `npc_base.gd` state machine
- **IMPORTS**: `NavigationAgent3D`, `AnimationTree`
- **GOTCHA**: NavigationAgent3D path updates are async; poll `is_navigation_finished()` and `get_next_path_position()` each frame
- **VALIDATE**: NPCs walk to waypoints smoothly, avoid obstacles, animations match state

### Task 5: Vehicle Physics Polish (Suspension, Drift, Handbrake)
- **ACTION**: Create `vehicle_physics.gd` as enhanced VehicleController, update vehicle scenes
- **IMPLEMENT**:
  - Suspension: expose `suspension_stiffness`, `suspension_damping`, `suspension_travel` per wheel
  - Engine: add `gear_ratios` array, `current_gear`, `engine_rpm`, `max_rpm`, `shift_up_rpm`, `shift_down_rpm`
  - Transmission: auto-shift based on RPM, `engine_force = engine_force * gear_ratio[current_gear]`
  - Drift: rear-wheel slip angle based on `steering * speed`, apply lateral force
  - Handbrake: `brake` on rear wheels only, `steering *= 1.5` for drift initiation
  - Visual: wheel meshes rotate with `rotation_degrees.y = steering * wheel_turn_factor`
  - Suspension visual: raycast from wheel position, move mesh up/down
  - Sound: engine pitch based on RPM, tire squeal on slip
- **MIRROR**: `vehicle_controller.gd:7-62` arcade physics, `VehicleBody3D` wheel setup
- **IMPORTS**: `VehicleBody3D`, `VehicleWheel3D`, `AudioStreamPlayer3D`
- **GOTCHA**: VehicleBody3D wheels are indexed 0-3 (FL, FR, RL, RR); motorcycle uses 0,1 only
- **VALIDATE**: Car accelerates through gears, drifts on handbrake, suspension visible, wheels rotate

### Task 6: Modular Building System
- **ACTION**: Create modular building pieces, update building.tscn and chunk scenes
- **IMPLEMENT**:
  - Pieces: `wall_piece.tscn` (4x3x0.3), `wall_corner.tscn` (4x3x4), `window_piece.tscn` (2x2x0.3), `door_piece.tscn` (2x3x0.3), `roof_piece.tscn` (4x0.3x4), `roof_corner.tscn`
  - Each piece: StaticBody3D + MeshInstance3D (GLTF or CSGBox) + CollisionShape3D + material_override (PBR)
  - Building composition: Node3D root with children pieces positioned via translation
  - LOD: high (full geometry), medium (simplified), low (billboard/impostor) — LODManager registers
  - Materials: brick.tres, concrete.tres, glass.tres, metal.tres, roof.tres per piece type
  - Enterable buildings: Area3D at door for trigger, interior scene loaded on entry
- **MIRROR**: `building.tscn:5-23` structure, `environment_streaming_enhanced.gd` chunk loading
- **IMPORTS**: `StandardMaterial3D`, `MeshInstance3D`, `LODManager` (register)
- **GOTCHA**: CSGBox is editor-only; use GLTF or ArrayMesh for runtime. UV mapping must be consistent for texture atlases.
- **VALIDATE**: Buildings compose correctly, materials apply, LOD switches at distance, collisions work

### Task 7: Road Network Enhancement
- **ACTION**: Update road pieces with markings, signs, proper geometry
- **IMPLEMENT**:
  - `road_straight.tscn`: Add lane marking MeshInstance3D (PlaneMesh, road_markings.tres), crosswalk decals at intervals
  - `road_curve.tscn`: Banked surface (rotate mesh), guardrail MeshInstance3D on outer edge
  - `road_intersection.tscn`: Traffic light meshes (red/yellow/green emission), crosswalk markings, turn lane arrows
  - Create `road_markings.tres`: StandardMaterial3D with albedo white/yellow, emission for night visibility
  - Shader: `road_markings.shader` with distance fade, wet look (roughness 0.4 when wet)
  - Traffic signs: separate scenes (speed_limit, stop, yield) as StaticBody3D + MeshInstance3D
  - Road network in zones: connect pieces with proper snapping (use GridMap or manual placement)
- **MIRROR**: `road_straight.tscn`, `road_curve.tscn`, `road_intersection.tscn` current structure
- **IMPORTS**: `StandardMaterial3D`, `ShaderMaterial`
- **GOTCHA**: Road pieces must align perfectly (use 10m grid); markings must be slightly above surface (0.01) to avoid Z-fighting
- **VALIDATE**: Roads connect seamlessly, markings visible day/night, wet shader works, traffic flows

### Task 8: Traffic AI Lane-Based Routing
- **ACTION**: Rewrite `traffic_ai.gd` for lane-aware, sign-obeying traffic
- **IMPLEMENT**:
  - Lanes: each road piece defines lane positions (left/right) as Vector3 arrays
  - Vehicles follow lane center: `target_position = lane_points[route_index]`
  - Traffic lights: Area3D at intersections, `TrafficLight` script with state machine (red/yellow/green timers)
  - Vehicles stop at red: raycast forward, if TrafficLight.red → `engine_force = -brake_force`
  - Speed limits: sign Area3D with `speed_limit` property, vehicles clamp `max_speed`
  - Spawn/despawn: vehicles spawn at zone edges, despawn when off-screen + margin
  - Vehicle pooling: reuse VehicleController instances instead of instantiate/free
- **MIRROR**: `traffic_ai.gd:14-55` current spawn/route system, `vehicle_controller.gd` physics
- **IMPORTS**: `VehicleController`, `Area3D`, `Timer`
- **GOTCHA**: Traffic lights need synchronization across intersection; use single TrafficLightController per intersection
- **VALIDATE**: Traffic flows in lanes, stops at red lights, obeys speed limits, no gridlock

### Task 9: Zone Population with Modular Buildings + Traffic
- **ACTION**: Update zone scenes (city_center, outskirts, residential_chunk, etc.) with new assets
- **IMPLEMENT**:
  - Replace single building instances with modular compositions
  - Add road network connecting zone chunks (straight, curve, intersection)
  - Place traffic signs, traffic lights at intersections
  - Populate with NPC spawn points (NavigationAgent3D will handle paths)
  - Define traffic routes as lane waypoints per zone
  - Add ambient props: electric poles, tea stalls, water tanks, signboards with PBR materials
- **MIRROR**: `city_center.tscn:23-51` current instance placement, `open_world.tscn` zone hierarchy
- **IMPORTS**: Modular building pieces, road pieces, urban assets
- **GOTCHA**: Zone scenes must stay under chunk_size (100m) for streaming; use sub-chunks if needed
- **VALIDATE**: Zones load/unload correctly, buildings/roads/NPCs/traffic all present

### Task 10: Landmark Interiors + Door Interaction
- **ACTION**: Make key landmarks enterable (bus terminal, market, college)
- **IMPLEMENT**:
  - Interior scenes: separate .tscn per landmark interior (floors, walls, NPCs, props)
  - Door: Area3D at entrance with `door_interaction.gd` — on player enter, `queue_free()` exterior, `add_child()` interior
  - Interior streaming: `interior_streaming.gd` loads/unloads based on player distance
  - Shop interaction: shopkeeper NPCs inside, `shop_interaction.gd` opens shop UI on interact
  - Exit: Area3D at interior door, reverse process
- **MIRROR**: `shop_interaction.gd:19-28` shopkeeper registration, `player_controller.gd:116-144` vehicle enter/exit
- **IMPORTS**: `Area3D`, `AnimationPlayer` (door swing), `CanvasLayer` (shop UI)
- **GOTCHA**: Camera must transition smoothly; use `camera.set_target()` for interior camera or reuse
- **VALIDATE**: Player enters/exits landmarks seamlessly, interiors have NPCs/shops

### Task 11: Camera Polish (Shake, FOV, Collision)
- **ACTION**: Update `third_person_camera.gd` and `camera.tscn`
- **IMPLEMENT**:
  - Sprint FOV: lerp `fov` from 75 to 90 when `player.is_sprinting`
  - Camera shake: `shake_intensity` property, apply random offset in `_process()`, decay over time
  - Impact shake: public `add_shake(intensity, duration)` called from player on jump land / collision
  - Collision margin: increase when close to walls, use raycast sphere cast
  - Smooth follow: existing `lerp()` for position/rotation is good; add `look_at()` smoothing
- **MIRROR**: `third_person_camera.gd:64-91` current smooth interpolation, collision raycast
- **IMPORTS**: `Tween` (for shake decay), `RandomNumberGenerator`
- **GOTCHA**: Shake must not affect `look_at()` target; apply offset to `global_position` only
- **VALIDATE**: Camera shakes on sprint/impact, FOV widens on sprint, no wall clipping

### Task 12: Foot IK for Player and NPCs
- **ACTION**: Create `foot_ik.gd` helper, integrate into AnimationTree
- **IMPLEMENT**:
  - Raycast from ankle down (length 0.5m) to ground
  - If hit, offset foot bone translation to match ground height
  - Blend IK weight based on foot contact (AnimationTree parameter `ik_weight_left/right`)
  - Player: call in `_physics_process()` after `move_and_slide()`
  - NPCs: call in `pedestrian_ai.gd _physics_process()`
  - Two-bone IK: use `Skeleton3D`'s `physical_bones_start_simulation()` or manual bone override
- **MIRROR**: Godot 4.8 Skeleton3D physical bones, AnimationTree IK nodes
- **IMPORTS**: `Skeleton3D`, `PhysicalBone3D`, `AnimationTree`
- **GOTCHA**: PhysicalBone3D requires `physical_bones_start_simulation()` on ready; IK nodes in AnimationTree are simpler for feet
- **VALIDATE**: Feet plant on uneven ground, steps, slopes; no floating/sinking

### Task 13: Material Library Expansion
- **ACTION**: Create missing PBR materials for building pieces, road markings, vehicle details
- **IMPLEMENT**:
  - `building_brick.tres`: albedo 0.75/0.45/0.4, roughness 0.85, normal map (brick pattern)
  - `building_concrete.tres`: albedo 0.7/0.7/0.72, roughness 0.8, normal (concrete stains)
  - `building_glass.tres`: transparency 1, roughness 0.1, metallic 0.05, cull_mode 0
  - `building_metal.tres`: albedo 0.6/0.6/0.65, roughness 0.3, metallic 0.9
  - `building_roof.tres`: albedo 0.5/0.5/0.55, roughness 0.7, metallic 0.1
  - `road_markings_white.tres`: albedo 1/1/1, roughness 0.1, emission 0.5 (night)
  - `road_markings_yellow.tres`: albedo 1/0.8/0, roughness 0.1, emission 0.5
  - `vehicle_paint.tres`: clearcoat 1.0, clearcoat_roughness 0.1, metallic 0.8
- **MIRROR**: `assets/materials/*.tres` current format
- **IMPORTS**: `StandardMaterial3D`
- **GOTCHA**: Glass needs `cull_mode = 0` (disabled) for double-sided; emission only visible with HDR/tonemapping
- **VALIDATE**: Materials render correctly in Forward+, PBR values match reference

### Task 14: Player Vehicle Enter/Exit Animation
- **ACTION**: Animate player entering/exiting vehicles
- **IMPLEMENT**:
  - AnimationTree: add `VehicleEnter` and `VehicleExit` states (one-shot)
  - In `player_controller.gd:_enter_vehicle()`: `animation_tree.travel("VehicleEnter")`, wait for animation end signal, then hide player
  - In `player_controller.gd:_exit_vehicle()`: show player at door position, `animation_tree.travel("VehicleExit")`
  - Vehicle door: AnimationPlayer on vehicle plays door open/close
  - Sync: player root position matches vehicle seat during animation
- **MIRROR**: `player_controller.gd:116-144` current instant enter/exit
- **IMPORTS**: `AnimationTree`, `AnimationPlayer` (vehicle door)
- **GOTCHA**: AnimationTree `travel()` is async; use `animation_finished` signal or poll `get_current_node()`
- **VALIDATE**: Smooth enter/exit animations, player positioned correctly in seat

---

## Testing Strategy

### Unit Tests

| Test | Input | Expected Output | Edge Case? |
|---|---|---|---|
| `test_player_momentum` | walk → sprint → stop | Velocity ramps up/down smoothly, no instant changes | Sprint toggle mid-walk |
| `test_player_slope_slide` | walk onto 50° slope | Player slides down, cannot walk up | Exactly at `floor_max_angle` |
| `test_player_step_height` | walk onto 0.4m step | Player climbs if step ≤ 0.3m, blocked if > 0.3m | Step at exactly 0.3m |
| `test_npc_navigation` | waypoint at (10,0,10) with obstacle | NPC pathfinds around, reaches target | Obstacle moves dynamically |
| `test_npc_animation_sync` | state = WALKING | AnimationTree plays Walk, speed matches velocity | State change mid-animation |
| `test_vehicle_gear_shift` | accelerate to max RPM | Gear shifts up, RPM drops, force maintained | Shift at redline |
| `test_vehicle_handbrake` | driving 20m/s + handbrake | Rear locks, drift initiates, steering amplified | Release handbrake mid-drift |
| `test_traffic_light_obey` | vehicle approaches red light | Vehicle stops before line, waits for green | Light turns green while stopping |
| `test_building_lod` | camera at 60m / 160m / 350m | High / Medium / Low / Culled | Exactly at boundary |
| `test_foot_ik` | walk on stairs | Feet plant on each step, no floating | Foot between steps |

### Edge Cases Checklist
- [ ] Player jumps while sprinting — maintains momentum
- [ ] NPC flees into building — NavigationAgent3D handles interior navmesh
- [ ] Vehicle flips — VehicleBody3D auto-rights or player ejected
- [ ] Traffic light changes while vehicle in intersection — vehicle clears intersection
- [ ] Player enters vehicle while NPC driver — NPC exits, player takes control
- [ ] Chunk unloads while NPC inside — NPC persists or despawns gracefully
- [ ] Day/night transition — streetlights, sky, traffic density all update
- [ ] Rain starts — wet road shader activates, traffic slows
- [ ] Player interacts with shopkeeper mid-walk — NPC stops, turns, talks
- [ ] Multiple NPCs same waypoint — avoidance prevents stacking

---

## Validation Commands

### Static Analysis
```bash
# Godot 4.8 project validation (run in Godot headless)
godot --headless --script-check --quit
```
EXPECT: Zero script errors, all class_name references valid

### Scene Validation
```bash
# Validate all .tscn files load without parse errors
godot --headless --check-scene res://scenes/main.tscn --quit
```
EXPECT: All scenes load, no missing ext_resource/sub_resource

### Unit Tests
```bash
# Run GUT tests (if GUT plugin installed)
godot --headless --run-tests --quit
```
EXPECT: All unit tests pass

### Manual Validation
- [ ] Open `scenes/main.tscn` in Godot editor, press F5
- [ ] Player: walk, sprint, jump, enter/exit vehicle — all animated, smooth
- [ ] NPCs: walk streets, avoid obstacles, animate per state
- [ ] Vehicles: drive, shift gears, drift on handbrake, suspension visible
- [ ] Traffic: flows in lanes, stops at lights, obeys signs
- [ ] Buildings: modular, PBR materials, LOD switches at distance
- [ ] Roads: markings visible day/night, wet look in rain
- [ ] Camera: shake on sprint/impact, FOV change, no wall clipping
- [ ] Foot IK: feet plant on stairs, slopes, uneven ground
- [ ] Zone streaming: chunks load/unload around player
- [ ] Day/night: sky, streetlights, traffic density change
- [ ] Landmarks: enterable, interiors have NPCs/shops

---

## Acceptance Criteria
- [ ] All tasks completed
- [ ] All validation commands pass
- [ ] Tests written and passing
- [ ] No type errors in GDScript
- [ ] No parse errors in .tscn files
- [ ] No lint errors (consistent formatting)
- [ ] Matches UX design (player/NPC animated, buildings modular, roads marked, movement smooth)
- [ ] Performance: ≥30 FPS on 6 GB RAM, ≥60 FPS on 8 GB RAM (Forward+)

## Completion Checklist
- [ ] Code follows discovered patterns (naming, error handling, logging, state machine, vehicle physics)
- [ ] Error handling matches codebase style (`get_node_or_null`, `push_error`)
- [ ] Logging follows conventions (`print()` for debug, `push_error()` for critical)
- [ ] Tests follow patterns (GUT-style, edge cases covered)
- [ ] No hardcoded values (all `@export` for tuning)
- [ ] Documentation updated (README.md phase status, material README)
- [ ] No unnecessary scope additions (NOT Building list respected)
- [ ] Self-contained — no questions needed during implementation

## Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| GLTF animation import issues (bone mapping, root motion) | High | Blocks Tasks 1, 3 | Use Kenney/Mixamo models with known Godot compatibility; test import early |
| NavigationAgent3D performance with 50+ NPCs | Medium | Frame drops | Distance-based AI updates, pooling, limit active agents |
| Vehicle physics instability (exploding wheels) | Medium | Broken driving | Conservative suspension values, clamp forces, test extensively |
| Modular building composition gaps | Low | Visual artifacts | Snap to grid, use consistent piece dimensions, test composition |
| AnimationTree state machine complexity | Medium | Bugs in transitions | Start simple (Idle/Walk/Run), add states incrementally |
| Chunk streaming with interiors | Medium | Memory leaks | Reference counting, `queue_free()` on unload, test rapid zone changes |
| Wet road shader on mobile renderer | Low (deferred) | Visual glitch | Feature flag for Forward+ only |

## Notes

- **Priority Order**: Tasks 1–2 (player) → 3–4 (NPCs) → 5 (vehicles) → 6–7 (buildings/roads) → 8 (traffic) → 9 (zones) → 10 (interiors) → 11–12 (polish) → 13 (materials) → 14 (vehicle anim)
- **Dependencies**: Task 1 blocks 2, 14; Task 3 blocks 4; Task 5 blocks 14; Task 6 blocks 9, 10; Task 7 blocks 8, 9; Task 8 blocks 9
- **Parallelizable**: Tasks 6, 7, 13 can proceed independently; Tasks 11, 12 can start after 1, 3
- **Asset Sources**: Use Kenney.nl "Character" pack for player/NPC models (CC0), Sketchfab free models for vehicles/buildings, custom Blender for modular pieces
- **Performance Budget**: 6 GB RAM target → limit concurrent chunks to 9, NPCs to 30, vehicles to 15, texture resolution 2K max for most
- **Godot Version**: 4.8 stable (Forward+ on Windows, Mobile Renderer for Android later)

---

## Output

### Plan File
```
.claude/PRPs/plans/maijdee-open-world-polish.plan.md
```

### Next Step
```
> Run `/prp-implement .claude/PRPs/plans/maijdee-open-world-polish.plan.md` to execute this plan.
```