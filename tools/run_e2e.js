#!/usr/bin/env node
// E2E journey runner for MAIJDÉE: OPEN WORLD (Godot 4.x).
//
// Runs the end-to-end user journeys against the real main scene and reports
// PASS/FAIL per journey. Each journey is a SceneTree script that boots
// scenes/main.tscn and drives the game with real keyboard input events.
//
// Usage:
//   node tools/run_e2e.js                  # run all journeys headless (fast)
//   node tools/run_e2e.js --only=vehicle   # run one journey
//   node tools/run_e2e.js --shots          # run windowed + save screenshots to .shots/e2e
//   node tools/run_e2e.js --shots=dir      # custom screenshot directory
//
// Godot discovery order: $GODOT_BIN, common install locations, PATH.
//
// NOTE: this project is a Godot game, so Playwright (browser automation)
// cannot drive it. These journeys are the Godot equivalent of Playwright
// E2E specs: real input events + assertions + screenshot artifacts.

const { spawnSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');

const JOURNEYS = [
  {
    id: 'courthouse',
    script: 'tools/e2e_courthouse_stairs.gd',
    title: 'Roam -> walk-in Main Judge Court -> stairs to 4th floor -> back to street',
  },
  {
    id: 'vehicle',
    script: 'tools/e2e_vehicle_tour.gd',
    title: 'Walk to car -> enter (F) -> drive/steer/brake/reverse -> FPP (V) -> exit (F)',
  },
  {
    id: 'judge-court-door',
    script: 'tools/e2e_judge_court_door.gd',
    title: 'Roam west -> Judge Court entrance trigger -> interior -> exit -> stable return',
  },
  {
    id: 'house-entry',
    script: 'tools/e2e_house_entry.gd',
    title: 'Residential house door -> interior -> exit -> stable return',
  },
  {
    id: 'roam',
    script: 'tools/e2e_roam_mechanics.gd',
    title: 'On-foot roam: walk, sprint, jump, first-person camera toggle',
  },
];

function parseArgs(argv) {
  const opts = { shots: null, only: null };
  for (const arg of argv) {
    if (arg === '--shots') opts.shots = '.shots/e2e';
    else if (arg.startsWith('--shots=')) opts.shots = arg.slice(8);
    else if (arg.startsWith('--only=')) opts.only = arg.slice(7);
  }
  return opts;
}

function findGodot() {
  const tried = [];
  const pushFile = (p) => {
    if (p && !tried.includes(p)) tried.push(p);
  };
  if (process.env.GODOT_BIN) pushFile(process.env.GODOT_BIN);

  // Directories that commonly hold a Godot download on dev machines.
  const dirs = [
    path.join(os.homedir(), 'Downloads'),
    path.join(os.homedir(), 'AppData', 'Local', 'Programs'),
    'C:/Program Files',
    'C:/Program Files (x86)',
    'D:/projects',
  ];
  for (const dir of dirs) {
    let entries = [];
    try {
      entries = fs.readdirSync(dir);
    } catch {
      continue;
    }
    for (const entry of entries) {
      if (!/^godot/i.test(entry)) continue;
      const full = path.join(dir, entry);
      let stat = null;
      try {
        stat = fs.statSync(full);
      } catch {
        continue;
      }
      if (stat.isFile() && /\.exe$/i.test(entry)) {
        pushFile(full);
      } else if (stat.isDirectory()) {
        let inner = [];
        try {
          inner = fs.readdirSync(full);
        } catch {
          continue;
        }
        const consoleExe = inner.find((f) => /godot.*console\.exe$/i.test(f));
        const guiExe = inner.find((f) => /godot.*\.exe$/i.test(f));
        if (consoleExe) pushFile(path.join(full, consoleExe));
        if (guiExe) pushFile(path.join(full, guiExe));
      }
    }
  }

  for (const p of tried) {
    try {
      if (fs.existsSync(p)) return p;
    } catch {
      /* keep looking */
    }
  }
  // PATH lookups
  const names = process.platform === 'win32' ? ['godot_console.exe', 'godot.exe', 'godot4.exe'] : ['godot', 'godot4'];
  for (const name of names) {
    const r = spawnSync(name, ['--version'], { encoding: 'utf8' });
    if (r.status === 0) return name;
  }
  return null;
}

function runJourney(godot, journey, opts) {
  const args = ['--path', ROOT, '--fixed-fps', '60', '--script', journey.script];
  if (!opts.shots) args.unshift('--headless');
  if (opts.shots) args.push('--', `--shots=${opts.shots}`);

  const started = Date.now();
  const res = spawnSync(godot, args, {
    cwd: ROOT,
    encoding: 'utf8',
    maxBuffer: 64 * 1024 * 1024,
    timeout: 10 * 60 * 1000,
  });
  const ms = Date.now() - started;
  const out = [(res.stdout || ''), (res.stderr || '')].join('\n');
  const lines = out.split(/\r?\n/);
  const fails = lines.filter((l) => l.startsWith('FAIL: '));
  const summary = lines.find((l) => /^E2E .* JOURNEY (OK|FAILED)/.test(l)) || '';
  const pass = res.status === 0 && / JOURNEY OK/.test(summary);
  return { pass, ms, fails, summary, out, status: res.status };
}

function main() {
  const opts = parseArgs(process.argv.slice(2));
  const godot = findGodot();
  if (!godot) {
    console.error('ERROR: Godot 4.x binary not found. Set GODOT_BIN env var to the Godot console executable.');
    process.exit(2);
  }

  const selected = opts.only ? JOURNEYS.filter((j) => j.id === opts.only) : JOURNEYS;
  if (selected.length === 0) {
    console.error(`ERROR: unknown journey '${opts.only}'. Available: ${JOURNEYS.map((j) => j.id).join(', ')}`);
    process.exit(2);
  }

  console.log(`E2E runner: ${selected.length} journey(s) | Godot: ${godot} | mode: ${opts.shots ? 'windowed+shots (' + opts.shots + ')' : 'headless'}`);
  console.log('');

  const results = [];
  for (const j of selected) {
    process.stdout.write(`RUN  ${j.id.padEnd(16)} ${j.title} ... `);
    const r = runJourney(godot, j, opts);
    results.push({ ...j, ...r });
    console.log(`${r.pass ? 'PASS' : 'FAIL'} (${(r.ms / 1000).toFixed(1)}s)`);
    if (!r.pass) {
      for (const f of r.fails) console.log('   ' + f);
      if (r.fails.length === 0) {
        const tail = r.out.trim().split(/\r?\n/).slice(-8).join('\n   ');
        console.log('   exit=' + r.status + '\n   ' + tail);
      }
    }
  }

  const passed = results.filter((r) => r.pass).length;
  console.log('');
  console.log(`E2E SUMMARY: ${passed}/${results.length} journeys passed`);
  for (const r of results) {
    console.log(`  ${r.pass ? 'PASS' : 'FAIL'}  ${r.id}`);
  }

  // Persist a machine-readable report for CI (full runs only).
  if (!opts.only) try {
    const outDir = path.join(ROOT, 'test-results');
    fs.mkdirSync(outDir, { recursive: true });
    const report = {
      date: new Date().toISOString(),
      mode: opts.shots ? 'windowed+shots' : 'headless',
      shots: opts.shots || null,
      godot,
      journeys: results.map((r) => ({
        id: r.id,
        title: r.title,
        script: r.script,
        passed: r.pass,
        durationMs: r.ms,
        summary: r.summary,
        failures: r.fails,
      })),
    };
    fs.writeFileSync(path.join(outDir, 'e2e-report.json'), JSON.stringify(report, null, 2));
    console.log(`Report: test-results/e2e-report.json`);
  } catch (err) {
    console.warn('Could not write report: ' + err.message);
  }

  process.exit(passed === results.length ? 0 : 1);
}

main();
