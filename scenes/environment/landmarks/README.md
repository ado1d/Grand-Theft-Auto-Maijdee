# Major Landmarks (5-8)

Recognizable Maijdee, Noakhali landmarks for the game world.

## Planned Landmarks

1. **Maijdee Chowrasta** — Central town square / intersection
2. **Noakhali District Collectorate** — Government office building
3. **Maijdee Govt. College** — Educational institution
4. **Maijdee Bus Terminal** — Transport hub
5. **Local Market (Bazar)** — Central marketplace
6. **Jame Masjid** — Community mosque
7. **Hospital / Health Complex** — Medical facility
8. **River Ghat** — Waterfront area

## Implementation

Each landmark is a composed scene using modular building pieces + unique landmark assets.

## Shaheed Minar Road (real-world landmark)

`shaheed_minar_road.tscn` recreates the Shaheed Minar Road Street View (Noakhali,
22.86685 N 91.09892 E): a 60 m red-brick 3-storey academic building with 36 arch
veranda bays and white trim, brick boundary wall with iron fence and gate, trees,
electric poles with cables, a 14 m wide road with trucks, rickshaws and pedestrians.

- Instance location in `open_world.tscn`: `Vector3(120, 0, 0)`
- Supporting props: `urban_assets/boundary_wall.tscn`, `urban_assets/tree.tscn`,
  `pieces/arch_veranda_piece.tscn`, `vehicle/truck.tscn`, `vehicle/rickshaw.tscn`,
  `road_network/road_wide.tscn`
- Materials: `materials/brick_red_large.tres`, `materials/plaster_white.tres`
- Validation: `D:\tmp\check-shaheed-minar.js`
