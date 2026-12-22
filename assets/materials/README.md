# PBR Material Library

StandardMaterial3D resources for Maijdee environment surfaces.

## Materials

| File | Surface | Albedo | Roughness | Metallic | Use Case |
|------|---------|--------|-----------|----------|----------|
| `asphalt.tres` | Asphalt road | 0.15,0.15,0.18 | 0.9 | 0.0 | Roads, streets |
| `concrete.tres` | Concrete | 0.7,0.7,0.72 | 0.8 | 0.1 | Buildings, sidewalks |
| `brick.tres` | Brick wall | 0.75,0.45,0.4 | 0.85 | 0.05 | Market buildings, walls |
| `metal.tres` | Metal | 0.6,0.6,0.65 | 0.3 | 0.9 | Electric poles, vehicles |
| `glass.tres` | Glass | 0.8,0.9,1.0 | 0.1 | 0.05 | Windows, storefronts |
| `roof.tres` | Roof | 0.5,0.5,0.55 | 0.7 | 0.1 | Building roofs |
| `mud.tres` | Mud/dirt | 0.4,0.3,0.25 | 0.95 | 0.0 | Unpaved roads |
| `vegetation.tres` | Vegetation | 0.3,0.5,0.2 | 0.9 | 0.0 | Trees, plants |
| `car.tres` | Car | 0.25,0.25,0.28 | 0.5 | 0.7 | Cars |
| `motorcycle.tres` | Motorcycle | 0.22,0.22,0.25 | 0.6 | 0.6 | Motorcycles |

## Usage

Load materials in GDScript:
```gdscript
var asphalt = preload("res://assets/materials/asphalt.tres")
mesh_instance.material_override = asphalt
```

Or assign directly in the Godot editor inspector.
