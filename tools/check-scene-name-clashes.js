// Regression check: instanced sub-scenes must not also have their children
// serialized into the parent scene (Godot "incoming node's name clashes" errors).
const fs = require('fs');

let bad = 0;
function fail(m) { console.log('FAIL: ' + m); bad++; }

function walk(dir, out) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    if (e.name === '.git' || e.name === '.godot' || e.name === '.shots') continue;
    const p = dir + '/' + e.name;
    if (e.isDirectory()) walk(p, out);
    else if (/\.tscn$/.test(e.name)) out.push(p);
  }
  return out;
}
const files = walk('scenes', []);

for (const f of files) {
  if (!fs.existsSync(f)) { fail(f + ': missing'); continue; }
  const lines = fs.readFileSync(f, 'utf8').split(/\r?\n/);
  // Collect instanced child nodes under the root.
  const instances = [];
  for (let i = 0; i < lines.length; i++) {
    const m = lines[i].match(/^\[node name="([^"]+)"[^\]]*parent="\."[^\]]*instance=ExtResource\(/);
    if (m) instances.push(m[1]);
  }
  for (const name of instances) {
    const re = new RegExp('^\\[node name="[^"]+"[^\\]]*parent="' + name + '(/|\")');
    const dup = lines.filter(l => re.test(l));
    if (dup.length > 0) {
      fail(`${f}: ${dup.length} node(s) duplicated under instanced node "${name}" (name clash)`);
    }
  }
  if (instances.length > 0) {
    console.log(`${f}: instanced [${instances.join(', ')}], duplicates check complete`);
  }
}

if (bad === 0) console.log('SCENE NAME CLASH CHECK OK');
process.exit(bad === 0 ? 0 : 1);
