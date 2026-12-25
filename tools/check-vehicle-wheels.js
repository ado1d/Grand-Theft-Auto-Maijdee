// Regression check: every vehicle's wheels must be mounted on the axle that is
// perpendicular to its direction of travel, and must touch the ground.
//   car_body.tscn  front +Z -> axle along X
//   truck.tscn     front -X -> axle along Z
//   rickshaw.tscn  front +X -> axle along Z
const fs = require('fs');

let bad = 0;
function fail(msg) { console.log('FAIL: ' + msg); bad++; }

const vehicles = [
  { file: 'scenes/vehicle/car_body.tscn', forward: [0, 0, 1], axle: [1, 0, 0], label: 'Z' },
  { file: 'scenes/vehicle/truck.tscn', forward: [1, 0, 0], axle: [0, 0, 1], label: 'X' },
  { file: 'scenes/vehicle/rickshaw.tscn', forward: [1, 0, 0], axle: [0, 0, 1], label: 'X' },
];

function dot(a, b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }

for (const v of vehicles) {
  if (!fs.existsSync(v.file)) { fail(v.file + ': missing'); continue; }
  const text = fs.readFileSync(v.file, 'utf8');
  const lines = text.split(/\r?\n/);

  // sub_resource id -> top_radius
  const radius = new Map();
  for (let i = 0; i < lines.length; i++) {
    const m = lines[i].match(/^\[sub_resource type="CylinderMesh" id="([^"]+)"\]$/);
    if (!m) continue;
    for (let j = i + 1; j < lines.length && !lines[j].startsWith('['); j++) {
      const rm = lines[j].match(/^top_radius = ([\d.]+)$/);
      if (rm) radius.set(m[1], parseFloat(rm[1]));
    }
  }

  let tires = 0, visibleTires = 0, forwardAligned = 0;
  for (let i = 0; i < lines.length; i++) {
    const nm = lines[i].match(/^\[node name="(Tire[^"H]*)" type="MeshInstance3D"/);
    if (!nm) continue;
    tires++;
    let transform = null, sub = null;
    for (let j = i + 1; j < lines.length && !lines[j].startsWith('['); j++) {
      const tm = lines[j].match(/^transform = Transform3D\(([^)]+)\)$/);
      if (tm) transform = tm[1].split(',').map(Number);
      const sm = lines[j].match(/^mesh = SubResource\("([^"]+)"\)$/);
      if (sm) sub = sm[1];
    }
    if (!transform) continue;
    // local Y axis of the cylinder = second basis triple
    const axle = [transform[3], transform[4], transform[5]];
    const alongForward = Math.abs(dot(axle, v.forward));
    if (alongForward > 0.2) {
      forwardAligned++;
      fail(`${v.file}: ${nm[1]} axle points along the travel direction (should be perpendicular, along ${v.label})`);
    } else {
      visibleTires++;
    }
    const oy = transform[10];
    const r = radius.get(sub);
    if (r !== undefined && Math.abs(oy - r) > 0.04) {
      fail(`${v.file}: ${nm[1]} centre height ${oy} does not match wheel radius ${r} (wheel should touch the ground)`);
    }
  }
  if (tires === 0) fail(v.file + ': no Tire nodes found');
  console.log(`${v.file}: ${tires} tires, ${visibleTires} correctly oriented`);
}

if (bad === 0) console.log('VEHICLE WHEEL CHECK OK');
process.exit(bad === 0 ? 0 : 1);
