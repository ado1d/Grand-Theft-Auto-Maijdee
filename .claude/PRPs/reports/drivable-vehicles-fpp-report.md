# Implementation Report: Drivable Vehicles, GTA-style Driving, FPP/TPP Cameras

## Summary

- All 4 vehicle types are drivable: car, motorcycle, truck and CNG auto-rickshaw
  (`rickshaw.tscn`); the cycle-rickshaw prop stays non-drivable as requested.
- Vehicles are `VehicleBody3D` scenes with `VehicleWheel3D` wheels + visible tire/hub
  meshes that steer and spin; wheel-less shells are instanced inside the roots.
- CNG redesigned from the reference: rounded green canopy, black fascia with round
  headlights, mirrors, windshield/wiper, interior seats + handlebar/dashboard.
- GTA-style handling in `vehicle_physics.gd`: per-type top speed/accel/brake/steer
  lock, speed-sensitive auto-centering steering, brake-then-reverse on S, Space
  handbrake, downforce, engine braking, motorcycle upright stabilization, safe exit side.
- Enter/exit: F picks the nearest vehicle in group `vehicles` within reach; the
  player collider is disabled while driving (it was pushing cars around).
- Cameras: V toggles FPP/TPP on foot and inside vehicles; TPP auto-centers behind
  the vehicle; FPP sits at the `CameraAnchor` (CNG interior visible), player model
  hidden on foot FPP.
- World fix: environment streaming now skips the landmark box so streamed city
  chunks no longer overlap the road (truck had been resting on a streamed terminal).
- Drivable car + motorcycle added near the landmark spawn; landmark trucks and
  CNGs are drivable.

## Validation

| Check | Result |
|---|---|
| `tools/test_driving.gd` (headless) | PASS — W 7.76 m/1.5s, steer 16.3°, brake 15.8→10.4 m/s, reverse -9.98 m/s; group/anchor/exit/camera API |
| `check-driving-feature.js`, `check-vehicle-wheels.js` | PASS |
| Existing 28 checkers | PASS |
| In-game captures | TPP/TPP-FPP for car + CNG, on-foot FPP, spawn view reviewed |
| Headless game run | no script errors |

## Files Changed

- `scripts/input_handler.gd` (handbrake, camera_toggle)
- `scripts/vehicle_physics.gd` (rewritten for GTA-style handling + visuals)
- `scripts/player_controller.gd` (nearest-vehicle enter, collider disable, exit pos)
- `scripts/third_person_camera.gd` (FPP/TPP, chase cam, FPP visibility)
- `scripts/environment_streaming_enhanced.gd` (landmark reserved box)
- `tools/build_vehicles.gd` (shells, drivable roots, CNG redesign, motorcycle)
- `scenes/vehicle/{car,truck,rickshaw,motorcycle,car_body}.tscn` + new shells
- `scenes/environment/landmarks/shaheed_minar_road.tscn` (drivable placements)
- `assets/materials/glass_clear.tres`
- `tools/test_driving.gd`, `tools/check-driving-feature.js`, `tools/check-vehicle-wheels.js`
- `tools/capture_game.gd`, landmark README
