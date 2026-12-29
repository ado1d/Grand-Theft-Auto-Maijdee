# Implementation Report: Enterable Buildings + Judge Court + Road Network

## Summary

- **Door mechanic** (`scripts/door_interaction.gd`): added `use_relative` teleport
  (trigger position + offset, so a building + underground interior can be instanced
  anywhere) and `return_to_entry` (interior exits return to the door the player
  used, remembering `last_entry_position`).
- **Judge Court** (`scenes/environment/landmarks/judge_court.tscn`): large 2-storey
  brick landmark with portico, windows, sign, entrance trigger and a full interior
  at y = -90: entrance hall, corridor, courtroom (judge bench + high chair, national
  emblem, witness box, lawyer tables, bar rail, 3-row public gallery, red carpet),
  judge's chamber (desk, chair, bookshelf, cabinet, meeting table), records room,
  clerk office, toilets, staircase to a mezzanine balcony with railings, lights,
  spawn + exit trigger. Room markers: RoomCourtroom, RoomJudgeChamber, RoomRecords,
  RoomClerkOffice, RoomToilets, RoomCorridor, RoomEntranceHall, RoomBalcony.
- **Residential houses**: 4 unique interior scenes `scenes/interiors/house_interior_a..d.tscn`
  (different layouts: 1-bed compact, 2-bed family, open-plan + study, 3-room family)
  with beds, wardrobes, sofa, TV, dining/coffee tables, kitchen counters, stove,
  sink, fridge, shower, toilet, basin, ceilings + lights. Each residential chunk
  has 4 entrance triggers (HouseEntrance1..4) using relative teleports to its
  own interior; exits return to the door.
- **Roads**: new `scenes/environment/zone/world_roads.tscn` connects the city
  centre to Shaheed Minar Road (east-west avenue), south to the residential
  neighbourhood (with access road), and the institutional branch to the campus.
  Districts repositioned in `open_world.tscn` (residential (-34,0,55), institutional
  (70,0,56), court (40,0,-15), outskirts (-70,0,30)) with the Judge Court beside
  the avenue. Environment streaming now reserves the whole hand-built town box.
- **Fix**: player `respawn_height` lowered to -250 so underground interiors don't
  trigger the fall respawn.
- Generator: `tools/build_interiors.gd` (merged meshes per material + colliders + lights).

## Validation

| Check | Result |
|---|---|
| `tools/test_enterable_buildings.gd` | PASS (court enter→interior→exit→return; house enter→interior→exit→return; all room markers) |
| `check-interiors.js` | PASS |
| All other checkers | PASS |
| Headless game run | clean |
| Interior captures | court courtroom/chamber/hall/balcony + 4 houses reviewed |

## Follow-up: Main Judge Court (Shaheed Minar Road building)

- The big Shaheed Minar Road building is the main Judge Court: added a real
  double wooden entrance door behind the porch (generator `_build_entrance_door`),
  a `CourtEntrance` trigger (→ interior at y=-90) and an open iron compound gate
  (white pillars + pyramid caps + two open barred leaves) in the fence gap.
- New 2-floor interior `scenes/interiors/main_court_interior.tscn` (58 x 16 m):
  ground floor entrance hall (double height), corridor, Courtroom 1 & 2 (bench,
  high chair, emblem, witness box, lawyer tables, bar rail, gallery), judge's
  chamber, clerk office, records room, bar room, toilets, staircase;
  first floor: Courtroom 3 & 4, Chief Magistrate office, library, bar lounge,
  records room, balcony railings around the hall opening.
- Interior exit returns to the porch. The earlier judge_court landmark stays in
  the world as a second court.
- Verified: tools/test_enterable_buildings.gd covers the main court entry/exit and
  all room markers; check-interiors.js PASS; captures of the courtroom, balcony
  and hall reviewed; porch door visible in landmark captures.

## Fix: stairs climbable + safe exit

- Staircases were vertical box steps with no walkable slope and walls crossing
  the stairwell; added invisible ramp colliders (`_ramp_collider`) to the main
  court staircase (and the judge court staircase) and opened the ground/first
  floor corridor walls at the stairwell (x 25..30) so the player can walk to
  the first floor.
- DoorTeleporter now pushes the player 1.2 m out of the entrance trigger when
  returning so it cannot immediately re-fire.
- New tests: `tools/test_stairs.gd` (player walks up to y=4.3 first floor) and
  `tools/test_exit_fall.gd` (exit returns outside and player stays on ground).

## Fix: 4-storey walk-in Main Judge Court + open verandas to the street

- Rebuilt `main_court_interior.tscn` INSIDE the Shaheed Minar Road building
  (same footprint, 4 storeys x 3.8 m = 15.2 m): ground entrance hall, corridor,
  4 courtrooms (one per floor pair), judge's chamber, clerk office, records,
  stairwell with 3 switchback flights (east lane up, west lane up, east lane up)
  reaching the top floor (y = 11.4), open verandas on floors 2-4.
- Building is now walk-in: removed `CourtEntrance` teleport + the building's
  solid collision block; interior at (0,0,-22.5) inside the hull.
- Building facade aligned to the deeper interior verandas: hollow brick shell
  (no more solid core filling the rooms), building brick piers + white
  balustrades + arches are the visible veranda front, interior corridor wall is
  the veranda back wall. Decorative fake stairs removed from the generator.
- Tests: new `tools/test_top_floor.gd` (RED before wiring: interior underground
  + CourtEntrance present; GREEN after: player walks from porch up to all 4
  floors 3.8 / 7.66 / 11.4 and veranda rays to the street hit nothing);
  `test_enterable_buildings.gd` updated (no teleport, marker + position checks);
  `test_stairs.gd` uses the new stairwell; checkers updated.

## Fix: stuck in doorways, stair wayfinding + realistic interior design

- Root cause of "stuck between door": the player capsule is 1.0 m across and
  office doorways were exactly 1.0 m (zero clearance); the courtrooms' gallery
  benches also ran full-width right behind the doorway. Fixed: widened every
  doorway (2.0 m offices, 2.7-3.0 m courtrooms), added wood door frames with
  open leaves, and split gallery benches into two blocks with a centre aisle.
- Furniture on upper floors was invisible: `_table/_chair/_bench` were
  hardcoded to y=0. They now take a floor Y offset, so all 4 floors are
  furnished.
- Stairs wayfinding: Label3D signs on every floor ("GROUND/FIRST/SECOND/TOP
  FLOOR", "<-- STAIRS TO UPPER FLOORS", "<-- STAIRS" along the corridor,
  "<-- STAIRS" + "FLOOR n" in the stairwell, room names over every door).
- Interior realism: wood-panelled courtroom walls + emblem, raised dais + high
  back judge chair, clerk desk, lawyer tables/chairs, bar rail, gallery benches
  with maroon cushions, ceiling beams, corridor runner carpet, notice boards,
  interior corridor windows, records shelves.
- Fixed grass ground z-fighting the court floor in-world (compound grass now
  only covers the front yard, outside the building footprint).
- New regression test `tools/test_interior_doors.gd`: walks through all 20
  doorways (5 rooms x 4 floors) with a 0.15 m offset — RED before (20 failures),
  GREEN after.
