const fs = require('fs');

let bad = 0;
function fail(msg) { console.log('FAIL: ' + msg); bad++; }

const required = [
  'scenes/environment/urban_assets/boundary_wall.tscn',
  'scenes/environment/urban_assets/tree.tscn',
  'scenes/environment/pieces/arch_veranda_piece.tscn',
  'scenes/vehicle/truck.tscn',
  'scenes/vehicle/rickshaw.tscn',
  'scenes/environment/road_network/road_wide.tscn',
  'scenes/environment/landmarks/academic_building.tscn',
  'scenes/environment/landmarks/shaheed_minar_road.tscn',
  'tools/build_academic_building.gd',
  'tools/gen_landmark_textures.py',
  'scripts/tree_foliage.gd',
  'shaders/foliage.gdshader',
  'assets/textures/brick_wall.png',
  'assets/textures/brick_wall_normal.png',
  'assets/textures/plaster_trim.png',
  'assets/textures/bark.png',
  'assets/textures/leaf_cluster.png',
  'assets/materials/brick_wall.tres',
  'assets/materials/plaster_trim.tres',
  'assets/materials/window_dark.tres',
  'assets/materials/bark.tres',
];
for (const f of required) {
  if (!fs.existsSync(f)) fail(f + ': missing');
}

if (fs.existsSync('scenes/environment/landmarks/academic_building.tscn')) {
  const b = fs.readFileSync('scenes/environment/landmarks/academic_building.tscn', 'utf8');
  if (!/brick_wall\.tres/.test(b)) fail('academic_building.tscn: missing brick_wall material');
  if (!/plaster_trim\.tres/.test(b)) fail('academic_building.tscn: missing plaster_trim material');
  if (!/window_dark\.tres/.test(b)) fail('academic_building.tscn: missing window_dark material');
  if (!/veranda_shadow\.tres|recess_dark\.tres/.test(b)) fail('academic_building.tscn: missing veranda recess material');
  for (const name of ['BrickWork', 'Trims', 'Windows', 'Recess', 'StairBoxL', 'StairBoxR']) {
    if (!new RegExp('\\[node name="' + name + '"').test(b)) fail('academic_building.tscn: missing node ' + name);
  }
  // Walk-in building: the solid collision block is gone; the court interior provides the colliders.
  if (/CollisionShape3D/.test(b)) fail('academic_building.tscn: building collision block should be removed (walk-in)');
  if (!/ArrayMesh/.test(b)) fail('academic_building.tscn: geometry was not baked into meshes');
  if (b.length < 200000) fail('academic_building.tscn: mesh payload suspiciously small');
}

if (fs.existsSync('tools/build_academic_building.gd')) {
  const g = fs.readFileSync('tools/build_academic_building.gd', 'utf8');
  if (!/const FLOORS := 4/.test(g)) fail('building generator: expected 4 storeys');
  if (!/const BAYS := 20/.test(g)) fail('building generator: expected 20 bays');
  if (!/_build_ground_floor/.test(g)) fail('building generator: missing ground floor builder');
  if (!/_build_veranda_floors/.test(g)) fail('building generator: missing veranda floors builder');
  if (!/_build_arched_floor/.test(g)) fail('building generator: missing arched top floor builder');
  if (!/_arch_ring\(/.test(g)) fail('building generator: missing arch ring geometry');
  if (!/recess,/.test(g)) fail('building generator: missing dark veranda recess panels');
  if (!/_build_internal_stairs/.test(g)) fail('building generator: missing internal east-end staircase');
  if (/_build_side_stairs/.test(g)) fail('building generator: staircase must be inside, not external');
  if (!/_build_corner_pilasters/.test(g)) fail('building generator: missing corner pilasters');
  if (!/apex_y/.test(g)) fail('building generator: missing pedimented entrance porch');
}

for (const f of ['scenes/vehicle/car_body.tscn', 'scenes/vehicle/truck.tscn', 'scenes/vehicle/rickshaw.tscn']) {
  if (!fs.existsSync(f)) fail(f + ': missing');
}
if (fs.existsSync('scenes/vehicle/car.tscn')) {
  const car = fs.readFileSync('scenes/vehicle/car.tscn', 'utf8');
  if (!/car_shell\.tscn|car_body\.tscn/.test(car)) fail('car.tscn: drivable car must use the detailed car shell/body model');
  if (!/VehicleBody3D/.test(car)) fail('car.tscn: drivable car physics body missing');
}
if (fs.existsSync('scenes/vehicle/truck.tscn')) {
  const t = fs.readFileSync('scenes/vehicle/truck.tscn', 'utf8');
  const ts = fs.existsSync('scenes/vehicle/truck_shell.tscn') ? fs.readFileSync('scenes/vehicle/truck_shell.tscn', 'utf8') : '';
  if (!/tire\.tres/.test(t)) fail('truck.tscn: missing realistic tire material');
  if (!/cargo_tarp\.tres/.test(t) && !/cargo_tarp\.tres/.test(ts)) fail('truck.tscn: missing cargo tarp');
}
if (fs.existsSync('scenes/vehicle/rickshaw.tscn')) {
  const r = fs.readFileSync('scenes/vehicle/rickshaw.tscn', 'utf8');
  const rs = fs.existsSync('scenes/vehicle/cng_shell.tscn') ? fs.readFileSync('scenes/vehicle/cng_shell.tscn', 'utf8') : '';
  if (!/car_paint_green\.tres/.test(r) && !/car_paint_green\.tres/.test(rs)) fail('rickshaw.tscn: missing CNG green paint');
  if (!/tire\.tres/.test(r)) fail('rickshaw.tscn: missing tire material');
}

if (fs.existsSync('scenes/environment/urban_assets/tree.tscn')) {
  const tr = fs.readFileSync('scenes/environment/urban_assets/tree.tscn', 'utf8');
  if (!/scripts\/tree_foliage\.gd/.test(tr)) fail('tree.tscn: must use the card-foliage script');
}

if (fs.existsSync('scripts/tree_foliage.gd')) {
  const tf = fs.readFileSync('scripts/tree_foliage.gd', 'utf8');
  if (!/MultiMesh/.test(tf)) fail('tree_foliage.gd: canopy should be a MultiMesh of leaf cards');
  if (!/LOBES/.test(tf)) fail('tree_foliage.gd: missing canopy lobes');
  if (!/leaf_cluster|foliage\.tres/.test(tf)) fail('tree_foliage.gd: missing leaf material');
  if (!/set_instance_color/.test(tf)) fail('tree_foliage.gd: missing per-leaf tint variation');
}

if (fs.existsSync('scenes/environment/landmarks/shaheed_minar_road.tscn')) {
  const c = fs.readFileSync('scenes/environment/landmarks/shaheed_minar_road.tscn', 'utf8');
  if (!/grass\.tres/.test(c)) fail('shaheed_minar_road.tscn: compound ground should use grass material');
  if (!/car_body\.tscn/.test(c)) fail('shaheed_minar_road.tscn: missing parked car in the compound');
  const bm = (function () {
    const i = c.indexOf('[node name="AcademicBuilding"');
    if (i === -1) return null;
    const line = c.slice(i).split('\n')[1] || '';
    return line.match(/position = Vector3\(0, 0, (-?[0-9.]+)\)/);
  })();
  if (!bm) fail('shaheed_minar_road.tscn: academic building position missing');
  else if (parseFloat(bm[1]) > -20) fail('shaheed_minar_road.tscn: building too close to the fence (need a garden gap, z <= -20, got ' + bm[1] + ')');
  const trees = (c.match(/instance=ExtResource\("uid:\/\/tree-scene"\)/g) || []).length;
  if (trees < 5) fail('shaheed_minar_road.tscn: expected >=5 trees, found ' + trees);
  const seeds = new Set((c.match(/seed_value = \d+/g) || []));
  if (seeds.size < 2) fail('shaheed_minar_road.tscn: trees should use varied seeds');
  if (!/electric-pole-scene/.test(c)) fail('shaheed_minar_road.tscn: missing electric poles');
  if (!/cable-span-scene/.test(c)) fail('shaheed_minar_road.tscn: missing cable spans');
  if (!/truck-scene/.test(c)) fail('shaheed_minar_road.tscn: missing truck');
  if (!/rickshaw-scene/.test(c)) fail('shaheed_minar_road.tscn: missing rickshaw');
  if (!/npc-scene/.test(c)) fail('shaheed_minar_road.tscn: missing NPCs');
  if (!/boundary_wall\.tscn/.test(c)) fail('shaheed_minar_road.tscn: missing boundary wall instances');
  if (!/academic_building\.tscn/.test(c)) fail('shaheed_minar_road.tscn: missing academic building');
  if (!/road_wide\.tscn/.test(c)) fail('shaheed_minar_road.tscn: missing wide road');
}

if (fs.existsSync('scenes/environment/urban_assets/boundary_wall.tscn')) {
  const t = fs.readFileSync('scenes/environment/urban_assets/boundary_wall.tscn', 'utf8');
  if (!/plaster_white\.tres/.test(t)) fail('boundary_wall.tscn: missing plaster_white cap');
  const bars = (t.match(/\[node name="Bar/g) || []).length;
  if (bars < 5) fail('boundary_wall.tscn: expected >=5 iron bars, found ' + bars);
  if (!/\[node name="Rail"/.test(t)) fail('boundary_wall.tscn: missing top rail');
}

if (fs.existsSync('scenes/environment/road_network/road_wide.tscn')) {
  const r = fs.readFileSync('scenes/environment/road_network/road_wide.tscn', 'utf8');
  if (!/size = Vector2\(14, 20\)/.test(r)) fail('road_wide.tscn: road must be 14 m wide (Vector2(14, 20))');
  if (!/size = Vector3\(14, 0\.2, 20\)/.test(r)) fail('road_wide.tscn: collision must be 14 m wide');
}

if (fs.existsSync('scenes/environment/zone/open_world.tscn')) {
  const ow = fs.readFileSync('scenes/environment/zone/open_world.tscn', 'utf8');
  if (!/shaheed_minar_road\.tscn/.test(ow)) fail('open_world.tscn: Shaheed Minar landmark not instanced');
} else {
  fail('open_world.tscn missing');
}

if (bad === 0) console.log('SHAHEED MINAR CHECK OK');
process.exit(bad === 0 ? 0 : 1);
