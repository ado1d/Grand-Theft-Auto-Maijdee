# Implementation Report: Shaheed Minar Road — Fidelity Pass 3 (Defect Fixes)

## Summary

Fixes for the issues reported against the new reference photos:
- Fence rebuilt to match the street view: low concrete kerb, white plastered posts
  with pyramid caps, open iron bar panels + rails (no brick base wall).
- Building: removed the external side staircase and moved the white staircase
  **inside** the east-end bay so it is visible through the open veranda bays and
  top-floor arches, like the reference. Balcony back walls now have two tall
  white-framed windows per bay (or a doorway every third bay), darker warm
  veranda shadow instead of black.
- Truck rebuilt: yellow cab with white roof/visor, black grille with slats,
  bumper, headlights/indicators, mirrors, white/blue cargo tarp with steel ribs,
  dark steel rims, dual rear wheels, mudguards and mud flaps.
- CNG rickshaws rebuilt: green body with hood, curved brow, green roof, dark
  interior/seats, windshield, headlight/taillights, 3 wheels with dark rims.
- Added materials: `truck_yellow`, `cargo_white`, `wheel_rim`, `veranda_shadow`.

## Validation

| Check | Status |
|---|---|
| Texture import | Pass |
| Building + vehicle generators | Pass |
| Landmark render (10 camera views) | Pass |
| In-game spawn capture | Pass |
| Checkers | Pass (all including updated `check-shaheed-minar.js`) |

## Files Changed

- `scenes/environment/urban_assets/boundary_wall.tscn` — rebuilt
- `tools/build_academic_building.gd`, `academic_building.tscn` — internal stairs, windows
- `tools/build_vehicles.gd`, `scenes/vehicle/{truck,rickshaw}.tscn` — rebuilt
- `assets/materials/{truck_yellow,cargo_white,wheel_rim,veranda_shadow}.tres` — new
- `tools/capture_landmark.gd`, `tools/check-shaheed-minar.js`, landmark README
