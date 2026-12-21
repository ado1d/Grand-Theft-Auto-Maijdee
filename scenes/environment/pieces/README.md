# Modular Building Pieces

Snap-together building components for rapid city construction.

## Pieces

| File | Description | Size |
|------|-------------|------|
| `wall_piece.tscn` | Standard wall segment | 4x4m |
| `wall_corner.tscn` | Corner wall piece | 4x4m |
| `window_piece.tscn` | Wall with window | 2x2m |
| `door_piece.tscn` | Wall with door | 1x2m |
| `roof_piece.tscn` | Flat roof segment | 4x4m |

## Snap Points

Each piece has Marker3D snap points:
- `SnapPointFront` / `SnapPointBack` — connect walls end-to-end
- `SnapPointLeft` / `SnapPointRight` — connect walls side-by-side

## Usage

Instantiate pieces and position them at snap points to build buildings quickly without manual placement.
