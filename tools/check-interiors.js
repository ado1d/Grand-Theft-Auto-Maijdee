// Check: enterable buildings (Judge Court + 4 unique house interiors + roads).
const fs = require('fs');
let bad = 0;
function fail(m) { console.log('FAIL: ' + m); bad++; }
function read(f) { if (!fs.existsSync(f)) { fail(f + ': missing'); return ''; } return fs.readFileSync(f, 'utf8'); }

const door = read('scripts/door_interaction.gd');
if (!/return_to_entry/.test(door)) fail('door_interaction.gd: missing return_to_entry');
if (!/use_relative/.test(door)) fail('door_interaction.gd: missing use_relative');
if (!/last_entry_position/.test(door)) fail('door_interaction.gd: missing entry memory');

const court = read('scenes/environment/landmarks/judge_court.tscn');
for (const n of ['"JudgeCourt"', '"Entrance"', '"Interior"', '"Exit"', '"RoomCourtroom"',
  '"RoomJudgeChamber"', '"RoomRecords"', '"RoomClerkOffice"', '"RoomToilets"',
  '"RoomCorridor"', '"RoomEntranceHall"', '"RoomBalcony"']) {
  if (!court.includes('[node name=' + n)) fail('judge_court.tscn: missing node ' + n);
}
if (!/door_interaction\.gd/.test(court)) fail('judge_court.tscn: missing door script');
if (!/return_to_entry = true/.test(court)) fail('judge_court.tscn: exit must return to entry');

const houses = ['a', 'b', 'c', 'd'];
for (const h of houses) {
  const t = read('scenes/interiors/house_interior_' + h + '.tscn');
  for (const n of ['RoomLiving', 'RoomKitchen', 'RoomBedroom', 'RoomBathroom', 'Exit']) {
    if (!t.includes('[node name="' + n + '"')) fail('house_interior_' + h + '.tscn: missing ' + n);
  }
  if (!/return_to_entry = true/.test(t)) fail('house_interior_' + h + '.tscn: exit must return to entry');
}

const chunk = read('scenes/environment/chunks/residential_chunk.tscn');
for (const h of ['HouseInteriorA', 'HouseInteriorB', 'HouseInteriorC', 'HouseInteriorD',
  'HouseEntrance1', 'HouseEntrance2', 'HouseEntrance3', 'HouseEntrance4']) {
  if (!chunk.includes('[node name="' + h + '"')) fail('residential_chunk.tscn: missing ' + h);
}

const roads = read('scenes/environment/zone/world_roads.tscn');
const roadCount = (roads.match(/instance=ExtResource\("uid:\/\/road-wide-scene"\)/g) || []).length;
if (roadCount < 5) fail('world_roads.tscn: expected road segments, found ' + roadCount);

const ow = read('scenes/environment/zone/open_world.tscn');
if (!/judge_court\.tscn/.test(ow)) fail('open_world.tscn: judge court not instanced');
if (!/world_roads\.tscn/.test(ow)) fail('open_world.tscn: world roads not instanced');

const pc = read('scripts/player_controller.gd');
const rm = pc.match(/respawn_height: float = (-?[\d.]+)/);
if (!rm || parseFloat(rm[1]) > -150) fail('player_controller.gd: respawn_height must be below the interiors (<= -150)');


// --- Main Judge Court (Shaheed Minar Road building) ---
// Walk-in 4-storey building: interior sits inside the building hull, stairs to
// every floor, open verandas on the upper floors.
const mc = read('scenes/interiors/main_court_interior.tscn');
for (const n of ['RoomCourtroom1', 'RoomCourtroom2', 'RoomCourtroom3', 'RoomCourtroom4',
  'RoomJudgeChamber', 'RoomClerkOffice', 'RoomRecords', 'RoomCorridor', 'RoomEntranceHall',
  'RoomStairs', 'RoomBalcony', 'RoomFloor3', 'RoomFloor4', 'Spawn']) {
  if (!mc.includes('[node name="' + n + '"')) fail('main_court_interior.tscn: missing ' + n);
}
const sm = read('scenes/environment/landmarks/shaheed_minar_road.tscn');
if (!/main_court_interior\.tscn/.test(sm)) fail('shaheed_minar_road.tscn: missing main court interior');
if (/CourtEntrance/.test(sm)) fail('shaheed_minar_road.tscn: CourtEntrance teleport should be removed');
if (!/name="MainCourtInterior"[^\n]*\nposition = Vector3\(0, 0, -22\.5\)/.test(sm))
  fail('shaheed_minar_road.tscn: MainCourtInterior must sit inside the building at (0,0,-22.5)');
if (!/GatePillarL/.test(sm) || !/GateLeafL/.test(sm)) fail('shaheed_minar_road.tscn: missing compound gate');
const ab = read('scenes/environment/landmarks/academic_building.tscn');
if (!/\[node name="Door"/.test(ab)) fail('academic_building.tscn: missing entrance door mesh');
if (/CollisionShape3D|BoxShape3D/.test(ab)) fail('academic_building.tscn: building collision must be removed (walk-in)');

if (bad === 0) console.log('INTERIORS CHECK OK');
process.exit(bad === 0 ? 0 : 1);
