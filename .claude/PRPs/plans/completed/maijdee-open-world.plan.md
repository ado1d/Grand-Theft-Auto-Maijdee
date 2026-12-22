# MAIJDÉE: OPEN WORLD — Refined Game Design & Technical Plan

**Version:** 1.0 (refined for review)  
**Status:** Draft — awaiting Plan Canvas approval  
**Genre:** Open-world action / crime / story-driven  
**Setting:** Maijdee, Noakhali, Bangladesh (~1–2 km²)  
**Perspective:** Third-person  
**Platforms:** Windows PC (primary); Android Mobile (deferred — post-MVP)  
**Engine:** Godot 4.x (Forward+ renderer on Windows; Mobile Renderer for Android later)  
**Scripting:** GDScript  
**Target RAM:** 8 GB (6 GB minimum)  
**Target FPS:** 30 (low-end), 60 (target hardware)

---

## 1. Executive Summary

MAIJDÉE: OPEN WORLD is a compact, GTA-inspired open-world action game set in a geographically recognizable recreation of Maijdee, Noakhali, Bangladesh. The player explores the city on foot and in vehicles, completes story missions, interacts with NPCs, and engages in combat — optimized for Windows PC (8 GB target, 6 GB minimum). Android Mobile support is deferred to post-MVP.

**Defining feature:** Not a massive map or AAA graphics, but the experience of exploring a familiar Bangladeshi city as a realistic, living open-world game on accessible hardware.

---

## 2. Platform & Performance Targets

| Target | Windows PC (min) | Windows PC (target) |
|--------|-----------------|---------------------|
| RAM | 6 GB | 8 GB |
| OS | Win 10/11 | Win 10/11 |
| GPU | Integrated or entry-level dedicated | Dedicated GPU |
| Renderer | Forward+ | Forward+ |
| Internal resolution | 1080p | 1080p–1440p |
| FPS target | 30 min | 60 target |
| Draw distance | Long | Long |
| NPC count | 30–50 visible | 30–50 visible |
| Active traffic | 15–25 | 15–25 |
| Shadows | Detailed | Detailed |

**Memory budget (proposed, not measured) — 8 GB target:**

| System | Target |
|--------|--------|
| Engine + core | 350 MB |
| Map + environment | 600 MB |
| Textures + materials | 800 MB |
| NPCs + AI | 350 MB |
| Player, vehicles, and physics | 350 MB |
| Audio | 150 MB |
| UI and gameplay systems | 250 MB |
| Rendering and temporary allocations | 500 MB |
| Reserve | 650 MB |
| **Total** | **~4.0 GB** |

**Important:** These are design targets, not guarantees. Validate on real Windows devices early (Phase 1).

### Android Mobile (deferred — post-MVP)

Android support will be added after the Windows MVP is complete. The Mobile Renderer and touch controls will be addressed in a later phase.

---

## 3. Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| Engine | Godot 4.x (Mobile Renderer) | Core engine, rendering, physics — selected over Unreal Engine 5 for mobile RAM constraints (6 GB target) and indie-scale iteration speed |
| Scripting | GDScript | Gameplay logic, rapid iteration |
| 3D modeling | Blender | Buildings, vehicles, characters, props |
| Textures | Krita / GIMP | PBR texture authoring |
| Materials | Material Maker | Procedural PBR materials |
| Version control | Git + Git LFS | Source control, large binary assets |
| Map reference | OpenStreetMap | Road network, geography |
| Audio | Godot AudioStreamPlayer + buses | SFX, music, ambience |
| UI | Godot Control nodes | HUD, menus, subtitles |

**Renderer decision:** Forward+ renderer on Windows for high-quality graphics (better shadows, reflections, post-processing). Mobile Renderer will be evaluated for Android in a post-MVP phase.

---

## 3.5. Engine Decision: Godot vs Unreal Engine

**Decision: Godot 4.x (Forward+ renderer on Windows)**

Unreal Engine 5 was considered for its out-of-the-box photorealism (Lumen, Nanite, Megascans), but was rejected for this project because:

- **UE5 is too heavy for 6–8 GB RAM Windows devices** — its memory footprint and build size are excessive for an indie open-world project.
- **Godot Forward+ on Windows** enables high-quality shadows, reflections, and post-processing within the 6–8 GB RAM budget.
- **GDScript iteration** is faster for a small indie team than Blueprints/C++.
- **Android deferred** — Mobile Renderer and touch controls will be addressed post-MVP.

**Revisit condition:** UE5 can be re-evaluated if the project scope shifts to AAA-scale or Windows-only high-end PC with no RAM constraints.

---

## 4. Map Design

### Scope targets

| Feature | Target |
|---------|--------|
| Playable area | 1–2 km² |
| Main roads | 3–5 |
| Secondary roads | 15–25 |
| Major landmarks | 5–8 |
| Enterable buildings | 8–15 |
| Total buildings | 150–350 (reused/modular) |
| NPCs visible | 15–30 |
| Active traffic | 8–20 |
| Story missions | 8–12 |
| Side missions | 10–15 |

### Zones

1. **City Center** — Busy markets, shops, restaurants, rickshaws, pedestrian crowds, traffic congestion.
2. **Residential Area** — Houses, apartments, player's home, tea stalls, quiet side streets.
3. **Institutional Area** — Schools, colleges, offices, public buildings, mission locations.
4. **City Outskirts** — Open spaces, less crowded roads, hideouts, chase sequences.

### Map workflow

1. Define playable boundaries.
2. Extract road network from OpenStreetMap (with attribution).
3. Reconstruct roads/intersections in Godot using modular road segments.
4. Identify 5–8 recognizable Maijdee landmarks via satellite + street photography references.
5. Build modular building library (residential, shops, apartments, market structures).
6. Add local environmental details: tea stalls, electric poles/wires, rooftop water tanks, drainage, footpaths, Bangla signboards.
7. Implement LOD and environment streaming.

**Licensing:** OpenStreetMap with attribution. Do not redistribute Google Maps satellite tiles as textures without permission. Prefer custom-made textures inspired by lawful references.

---

## 5. Graphics & Texture Pipeline

### Visual direction

Modern indie realism with GTA-inspired environmental detail. Believability comes from materials, lighting, composition, and atmosphere — not polygon count.

### PBR material targets (per surface)

| Surface | Maps | Notes |
|---------|------|-------|
| Asphalt | Albedo, Normal, Roughness | Cracks, faded markings |
| Concrete | Albedo, Normal, Roughness | Stains, wear, patches |
| Brick | Albedo, Normal, Roughness | Brick pattern, dirt |
| Metal | Albedo, Normal, Roughness, Metallic | Rust, scratches |
| Glass | Albedo, Normal, Roughness | Reflection, tint |
| Mud | Albedo, Normal, Roughness | Uneven, dirt patches |
| Roof | Albedo, Normal, Roughness | Weathering, stains |
| Vegetation | Albedo, Normal, Roughness | Color variation |

### Texture resolution targets

| Asset | Windows (8 GB) |
|-------|----------------|
| Main buildings | 2048–4096 |
| Road materials | 2048–4096 |
| Player character | 4096 |
| Major vehicles | 4096 |
| Small props | 1024–2048 |
| Distant buildings | 512–1024 |

**Techniques:** Texture atlases for repeated urban assets, shared materials, mipmaps, texture compression, baked lighting, reflection probes, selective real-time shadows, wet-road material variants, atmospheric fog, tuned exposure/color grading.

**Avoid on mobile:** Expensive full-screen reflections, real-time global illumination, ray tracing.

---

## 6. Lighting & Weather

### Day/night cycle
- Sunrise, daytime, sunset, night
- Dynamic sky and sun direction
- Streetlights activate at night
- Interior lighting for selected enterable buildings
- Time-dependent NPC/traffic activity

### Weather
- Clear, cloudy, light rain (initial)
- Heavy rain as optional higher-quality setting
- Rain affects: road appearance, ambient sound, visibility, traffic behavior

### Wet roads
- Darkened asphalt material variant
- Wet reflections via shader/material parameters
- Rain droplets on selected surfaces
- Predefined puddle locations

---

## 7. Player & Gameplay Systems

### Player controller
- Third-person movement: walk, sprint, jump
- Camera control (orbital, collision-aware)
- Weapon aiming and shooting
- Health and damage system
- Interaction system (enter/exit vehicles, talk to NPCs, open doors)
- Mission progression tracking

### Vehicles (initial)
- Motorcycle, sedan, pickup/local small vehicle
- Arcade-style physics (not simulation)
- Acceleration, braking, steering
- Collision and basic damage
- Entry/exit, spawning, despawning
- AI traffic using same controller with simplified input

### Combat
- Basic firearm system (aim, shoot, reload)
- Health and damage
- Enemy AI with simple cover behavior
- Police response / wanted system
- Limited weapon inventory

**Input:** Keyboard/mouse + gamepad on Windows.

---

## 8. NPC & AI Systems

### NPC types
Pedestrians, shopkeepers, drivers, police, criminals, mission characters, local residents.

### Behavior (finite-state machine)
Idle → Walking → Working → Talking → Investigating → Fleeing → Fighting → Returning to routine.

### Activities
- Walking streets, visiting shops, talking, waiting roadside
- Reacting to traffic, fleeing gunfire, reporting crimes
- Daily schedules (time-dependent)

### Optimization
- Distance-based AI updates (distant NPCs update less frequently)
- Reduced animation complexity at distance
- Navigation updates only when necessary
- NPC pooling
- Limited active perception outside player area

---

## 9. Story & Missions

### Working story: "The Other Side"
A young man from Maijdee becomes involved in a local conflict after a family member is caught in a criminal network. Ordinary life → crime → rival groups → police pressure → personal conflict.

### Main missions (8–12)
1. A Normal Day — tutorial, introduction to controls and neighborhood
2. The Delivery — driving objective, first crime involvement
3. Wrong People — investigation, dialogue, tension escalation
4. The Chase — vehicle pursuit, police response
5. The Hideout — exploration, stealth/combat
6. First Fight — combat introduction
7. The Local Network — NPC dialogue, mission branching
8. Final Decision — climax, multiple endings based on player choices

### Mission features
Driving objectives, NPC dialogue, combat, investigation, police escape, timed activities, multiple locations, optional objectives, story progression, side missions.

**Target length:** 5–10 minutes per mission. Reuse world locations intelligently.

---

## 10. Open-World Immersion

### World systems
- Day/night cycle, traffic variation, NPC routines
- Shop interactions, police patrols, random events
- Side missions, hidden locations, collectibles
- Ambient sound, vehicle interactions, basic crime/wanted system

### Bangladeshi atmosphere
- Rickshaws, motorcycles, local cars, CNG auto-rickshaws
- Tea stalls, Bangla signboards, roadside shops
- Concrete buildings, rooftop water tanks, electric poles/wires
- Street vendors, local traffic sounds, pedestrian conversations
- Market ambience

---

## 11. Technical Architecture

### Core modules (Godot autoloads/singletons)
- PlayerController
- ThirdPersonCamera
- CharacterAnimation (AnimationTree)
- VehicleController
- TrafficManager
- NPC AI Manager + State Machine
- CombatSystem + WeaponSystem
- HealthSystem
- PoliceWantedSystem
- MissionManager
- DialogueSystem
- WorldTimeSystem
- WeatherManager
- SaveLoadSystem
- EnvironmentStreamingManager (chunk-based)
- NavigationSystem
- AudioManager
- UIHUD

### Development principles
- Modular gameplay architecture
- Reusable assets (modular buildings, shared materials)
- Data-driven missions and NPCs (Godot Resources)
- Object pooling
- Chunk-based environment loading
- Performance profiling built-in from Phase 1
- Platform-specific graphics settings
- Minimal runtime allocations

---

## 12. Graphics Profiles

| Setting | Windows Low (6 GB) | Windows High (8 GB) |
|---------|-------------------|---------------------|
| Internal resolution | 1080p | 1080p–1440p |
| Renderer | Forward+ | Forward+ |
| Shadow distance | Medium | Long |
| Shadow quality | Medium | Detailed |
| Texture resolution | Medium | High |
| NPC count | 30 | 50 |
| Active traffic | 15 | 25 |
| Draw distance | Long | Long |
| Post-processing | Moderate | Full |
| FPS target | 30 | 60 |

**Graphics settings menu:** Resolution, render scale, texture quality, shadow quality, view distance, NPC density, traffic density, anti-aliasing, post-processing, FPS cap.

---

## 13. Development Roadmap

### Phase 1: Visual & Gameplay Prototype (Weeks 1–4)
- One small Maijdee street scene
- Third-person movement + camera
- One realistic building with PBR materials
- Road materials (asphalt, markings)
- One motorcycle + one car (basic physics)
- Windows KB/Mouse + gamepad test
- Performance test on target 6 GB (minimum) and 8 GB (target) Windows hardware

**Gate:** Game looks convincing and runs at 30 FPS on 6 GB, 45+ FPS on 8 GB.

### Phase 2: Environment Pipeline (Weeks 5–8)
- Reusable building asset library (modular)
- PBR materials for all surface types
- Road network reconstruction from OSM data
- 5–8 major landmarks
- Urban asset library (tea stalls, poles, signs, tanks)
- LOD models
- Environment streaming (chunk-based)

**Gate:** Scalable workflow for creating real-world-inspired city blocks.

### Phase 3: Open-World Map (Weeks 9–14)
- City Center zone
- Residential zone
- Institutional zone
- Outskirts zone
- Landmarks placed
- Traffic routes defined
- 5–10 enterable buildings

**Gate:** Freely explorable city with no major frame drops on 6 GB minimum, 60 FPS on 8 GB.

### Phase 4: Living City (Weeks 15–20)
- Pedestrian AI (state machine)
- Traffic AI
- NPC daily routines
- Shop interactions
- Day/night cycle
- Police patrols
- Random encounters/events

**Gate:** World feels alive without player intervention.

### Phase 5: Action Gameplay (Weeks 21–26)
- Combat system (weapons, aim, shoot, reload)
- Enemy AI + cover
- Wanted system + police pursuit
- Vehicle chases
- Health/damage

**Gate:** GTA-inspired gameplay loop is fun and stable.

### Phase 6: Story (Weeks 27–34)
- Mission manager
- Dialogue system
- 8–12 story missions
- Cutscenes (simple, engine-based)
- Side missions (10–15)
- Multiple endings

**Gate:** Playable story campaign from start to finish.

### Phase 7: Optimization & Release (Weeks 35–40)
- Windows profiling (GPU, CPU, memory)
- Memory optimization to stay under budget
- Graphics settings tuned
- Save/load system
- UI polish
- Audio polish
- Real device testing (Windows)

**Gate:** Stable Windows build, 30 FPS on 6 GB RAM, 60 FPS on 8 GB target.

---

## 14. MVP: Minimum Viable Game

- One compact Maijdee neighborhood (~3–4 blocks)
- One playable character
- One motorcycle, one car
- Realistic roads + modular buildings
- Basic third-person movement
- Basic driving (arcade physics)
- 10–15 NPCs
- Basic traffic (5–10 vehicles)
- One enterable building
- One weapon
- One enemy type
- One police response mechanic
- Three story missions
- Day/night cycle
- Basic save/load
- Android + Windows builds

**MVP goal:** Prove core loop is fun, visually convincing, and technically viable before expanding.

---

## 15. Features to Avoid Initially (Post-MVP)

- Multiplayer
- Massive city maps (>5 km²)
- LLM-driven NPCs
- Hundreds of simultaneous NPCs
- Full interior simulation for all buildings
- Destructible buildings
- Realistic vehicle simulation
- AAA cinematics
- Real-time global illumination / ray tracing
- Large weapon inventories
- Multiple cities
- Complex police simulation

---

## 16. Risks & Mitigation

| Risk | Mitigation |
|------|-----------|
| Forward+ renderer may not work on integrated GPUs | Fall back to Mobile Renderer on Windows for integrated graphics |
| OSM road data doesn't match Maijdee exactly | Use OSM as reference, hand-tune key intersections and landmarks |
| 6 GB RAM insufficient for target scope | Start with MVP scope; profile early; reduce asset counts |
| Vehicle physics feel poor on KB/Mouse | Iterate on controls in Phase 1; arcade tuning over simulation |
| NPC AI impacts frame rate | Distance-based updates, pooling, limited perception from day one |
| Asset pipeline too slow | Modular reusable assets; texture atlases; shared materials |
| Bangla text rendering issues | Test Godot font support for Bangla early; use fallback fonts |

---

## 17. Success Criteria (Definition of Done for MVP)

- [ ] Game builds and runs on Windows (6 GB RAM) at ≥30 FPS
- [ ] Game builds and runs on Windows (8 GB RAM, Forward+ renderer) at ≥60 FPS
- [ ] Player can walk, drive, shoot, and interact without blockers
- [ ] One neighborhood is explorable with traffic and NPCs
- [ ] Three story missions are completable start-to-finish
- [ ] Save/load works across sessions
- [ ] No crashes during 30-minute play session
- [ ] Bangla signboards and UI display correctly

---

## Review Questions for Plan Canvas

1. Is the 1–2 km² scope appropriate for a first open-world Godot project on Windows (6–8 GB RAM)?
2. Should Phase 1 target a single street or a full small neighborhood?
3. Are the graphics profiles (Low/High for 6 GB / 8 GB Windows) sufficient?
4. Is Forward+ renderer on Windows worth the focus, or should we start simpler?
5. Is the 40-week roadmap realistic for a small team?
6. Any systems missing that are critical for the MVP?
7. Android is deferred — should it stay that way, or reconsider?
