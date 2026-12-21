# Road Network

Road segments and intersections reconstructed from OpenStreetMap data for Maijdee.

## Road Pieces

| File | Description |
|------|-------------|
| `road_straight.tscn` | Straight road segment |
| `road_intersection.tscn` | 4-way intersection |
| `road_curve.tscn` | Curved road segment |
| `road_markings.tscn` | Road lane markings |

## Materials

- `assets/materials/asphalt.tres` — Road surface
- White/yellow markings for lanes

## OSM Import

Road centerlines are imported from OpenStreetMap and converted to Godot road segments using the import script in `scripts/road_import.gd`.
