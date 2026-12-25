# Implementation Report: Shaheed Minar Road — Fidelity Pass 2 + Vehicles

## Summary

Second fidelity pass against two new Street View reference photos:
- Building: added white pedimented entrance porch (tympanum + sign), white external
  staircase on the east end wall (zig-zag flights with landings, parapet, handrails),
  white corner pilasters, brick caps on the roof stair-heads.
- Layout: moved the building back to z = -22.5 so there is a ~6.5 m garden gap
  between fence and facade; extended the grass compound; moved trees into the gap.
- Parked white car inside the compound near the gate (as in the reference).
- Vehicles: new materials (car paints, tire, chrome, lights, chassis, cargo tarp)
  and a generator (`tools/build_vehicles.gd`) producing:
  - `car_body.tscn` — white sedan with glass, lights, bumpers, wheels; used by the
    drivable `car.tscn` (physics body retained, collision/wheels aligned) and the
    parked car in the landmark
  - `truck.tscn` — covered cargo truck with ribbed cargo box, cab, 6 wheels
  - `rickshaw.tscn` — green CNG auto-rickshaw with 3 wheels, seats, canopy

## Files Changed

| File | Action |
|---|---|
| `tools/build_academic_building.gd` | UPDATED (porch, stairs, pilasters, stair caps) |
| `scenes/environment/landmarks/academic_building.tscn` | REGENERATED |
| `scenes/environment/landmarks/shaheed_minar_road.tscn` | UPDATED (gap, parked car) |
| `tools/build_vehicles.gd` | CREATED |
| `scenes/vehicle/car_body.tscn` | CREATED |
| `scenes/vehicle/car.tscn` | UPDATED (uses car_body, fits collision) |
| `scenes/vehicle/truck.tscn` | REBUILT |
| `scenes/vehicle/rickshaw.tscn` | REBUILT |
| `assets/materials/*.tres` (9 new) | CREATED |
| `tools/capture_landmark.gd` | UPDATED (extra camera angles) |
| `tools/check-shaheed-minar.js` | UPDATED |
| `scenes/environment/landmarks/README.md` | UPDATED |

## Validation Results

| Check | Status | Notes |
|---|---|---|
| Godot import | Pass | `--headless --import` |
| Building / vehicle bake | Pass | generators run cleanly |
| Visual render | Pass | 8 landmark shots + in-game spawn capture reviewed |
| Game run | Pass | capture_game on main.tscn, no errors |
| Checkers | Pass | 28/28 including updated `check-shaheed-minar.js` |

## Known follow-ups

- Road props (crosswalks, distant buildings) and terrain are still placeholders.
- Trucks/rickshaws are static props (no driving animation in the landmark).
