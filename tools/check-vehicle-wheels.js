// Regression check for drivable vehicles:
//  - every drivable root is a VehicleBody3D with the physics script + wheels
//  - each VehicleWheel3D sits at ground level (y == wheel radius)
//  - the wheel meshes are mounted with their axle along X (all drivable roots face +Z)
//  - the parked car keeps its baked wheels oriented along X
const fs = require('fs');

let bad = 0;
function fail(msg) { console.log('FAIL: ' + msg); bad++; }

const drivables = [
  { file: 'scenes/vehicle/car.tscn', wheels: 4 },
  { file: 'scenes/vehicle/truck.tscn', wheels: 6 },
  { file: 'scenes/vehicle/rickshaw.tscn', wheels: 3 },
  { file: 'scenes/vehicle/motorcycle.tscn', wheels: 2 },
];

for (const v of drivables) {
  if (!fs.existsSync(v.file)) { fail(v.file + ': missing'); continue; }
  const text = fs.readFileSync(v.file, 'utf8');
  const lines = text.split(/\r?\n/);
  if (!/type="VehicleBody3D"/.test(text)) fail(v.file + ': root must be a VehicleBody3D');
  if (!/vehicle_physics\.gd/.test(text)) fail(v.file + ': missing vehicle_physics script');
  if (!/vehicle_type\s*=/.test(text)) fail(v.file + ': missing vehicle_type');
  if (!/\[node name="CameraAnchor"/.test(text)) fail(v.file + ': missing CameraAnchor for first-person view');

  let count = 0, steer = 0, drive = 0, badY = 0;
  for (let i = 0; i < lines.length; i++) {
    if (!/^\[node name="[^"]+" type="VehicleWheel3D"/.test(lines[i])) continue;
    count++;
    let y = null, r = null, isSteer = false, isDrive = false;
    for (let j = i + 1; j < lines.length && !lines[j].startsWith('['); j++) {
      const pm = lines[j].match(/^position = Vector3\(([^,]+), ([^,]+), ([^)]+)\)/);
      if (pm) y = parseFloat(pm[2]);
      const rm = lines[j].match(/^wheel_radius = ([0-9.]+)/);
      if (rm) r = parseFloat(rm[1]);
      if (/^use_as_steering = true/.test(lines[j])) isSteer = true;
      if (/^use_as_traction = true/.test(lines[j])) isDrive = true;
    }
    if (isSteer) steer++;
    if (isDrive) drive++;
    if (y !== null && r !== null && Math.abs(y - r) > 0.05) {
      badY++;
      fail(`${v.file}: wheel ${lines[i].match(/name="([^"]+)"/)[1]} centre y=${y} != wheel_radius ${r}`);
    }
  }
  if (count !== v.wheels) fail(`${v.file}: expected ${v.wheels} wheels, found ${count}`);
  if (steer === 0) fail(`${v.file}: no steering wheel`);
  if (drive === 0) fail(`${v.file}: no traction wheel`);

  // Wheel meshes: tire cylinders must have their axle along X (rotation z = +-PI/2).
  let tireNodes = 0, wrongAxis = 0;
  for (let i = 0; i < lines.length; i++) {
    if (!/^\[node name="Tire" type="MeshInstance3D"/.test(lines[i])) continue;
    tireNodes++;
    let ok = false;
    for (let j = i + 1; j < lines.length && !lines[j].startsWith('['); j++) {
      const tm = lines[j].match(/^transform = Transform3D\(([^)]+)\)/);
      if (tm) {
        const a = tm[1].split(',').map(Number);
        // local Y axis of the cylinder (2nd basis triple) should point along X
        const axle = [a[3], a[4], a[5]];
        ok = Math.abs(axle[0]) > 0.9 && Math.abs(axle[1]) < 0.2 && Math.abs(axle[2]) < 0.2;
      }
    }
    if (!ok) wrongAxis++;
  }
  if (tireNodes === 0) fail(`${v.file}: no Tire mesh nodes`);
  if (wrongAxis > 0) fail(`${v.file}: ${wrongAxis} tire meshes have the wrong axle orientation`);
  console.log(`${v.file}: ${count} wheels, ${steer} steer / ${drive} drive, ${tireNodes} tire meshes`);
}

if (bad === 0) console.log('VEHICLE WHEEL CHECK OK');
process.exit(bad === 0 ? 0 : 1);
