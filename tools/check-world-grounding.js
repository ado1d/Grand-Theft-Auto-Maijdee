// Regression check: the OpenWorld instance in main.tscn must stay at the world
// origin with zero height offset. An accidental editor drag leaves a transform
// like (-59.7, 2.55, 31.0), which lifts the whole landmark (building, road,
// trees) above the ground plane.
const fs = require('fs');

let bad = 0;
function fail(msg) { console.log('FAIL: ' + msg); bad++; }

const file = 'scenes/main.tscn';
if (!fs.existsSync(file)) {
  fail(file + ': missing');
} else {
  const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/);
  const idx = lines.findIndex(l => l.startsWith('[node name="OpenWorld"') && l.includes('instance='));
  if (idx === -1) {
    fail('main.tscn: OpenWorld instance not found');
  } else {
    let y = 0, x = 0, z = 0, found = false;
    for (let j = idx + 1; j < lines.length && !lines[j].startsWith('['); j++) {
      const t = lines[j].match(/^(?:transform = Transform3D\()?([^)]+)\)?$/);
      if (lines[j].startsWith('transform = Transform3D(')) {
        const v = lines[j].replace(/^transform = Transform3D\(/, '').replace(/\)$/, '').split(',').map(Number);
        x = v[9]; y = v[10]; z = v[11]; found = true;
      } else if (lines[j].startsWith('position = Vector3(')) {
        const v = lines[j].replace(/^position = Vector3\(/, '').replace(/\)$/, '').split(',').map(Number);
        x = v[0]; y = v[1]; z = v[2]; found = true;
      }
    }
    if (found && (Math.abs(x) > 0.001 || Math.abs(y) > 0.001 || Math.abs(z) > 0.001)) {
      fail('main.tscn: OpenWorld is offset to (' + x + ', ' + y + ', ' + z + '); must be at (0, 0, 0) so the landmark sits on the ground plane');
    }
  }
  // The present player spawn must still be at ground height (y ~ 1.2) at the landmark.
  const pIdx = lines.findIndex(l => l.startsWith('[node name="Player"') && l.includes('instance='));
  if (pIdx !== -1) {
    let ok = false;
    for (let j = pIdx + 1; j < lines.length && !lines[j].startsWith('['); j++) {
      const m = lines[j].match(/Vector3\(0, ([\d.]+), 0\)/);
      if (m && parseFloat(m[1]) > 0.2) ok = true;
      const t = lines[j].match(/Transform3D\([^)]*,\s*0,\s*([\d.]+),\s*0\)/);
      if (t && parseFloat(t[1]) > 0.2) ok = true;
    }
    if (!ok) fail('main.tscn: Player spawn must be above ground');
  }
}

if (bad === 0) console.log('WORLD GROUNDING CHECK OK');
process.exit(bad === 0 ? 0 : 1);
