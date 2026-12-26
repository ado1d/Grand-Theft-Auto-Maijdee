// Feature check: drivable vehicles + GTA-style controls + FPP/TPP cameras.
const fs = require('fs');
let bad = 0;
function fail(msg) { console.log('FAIL: ' + msg); bad++; }
function read(f) { if (!fs.existsSync(f)) { fail(f + ': missing'); return ''; } return fs.readFileSync(f, 'utf8'); }

// Input actions
const input = read('scripts/input_handler.gd');
if (!/"handbrake"\s*:\s*\[/.test(input)) fail('input_handler: missing handbrake action');
if (!/"camera_toggle"\s*:\s*\[/.test(input)) fail('input_handler: missing camera_toggle action');
if (!/"v"\s*:\s*KEY_V/.test(input)) fail('input_handler: camera_toggle key V not mapped');

// Vehicle physics
const vp = read('scripts/vehicle_physics.gd');
for (const t of ['"truck"', '"rickshaw"', '"motorcycle"']) {
  if (!new RegExp('\\t\\t' + t + ':').test(vp)) fail('vehicle_physics: missing handling block for ' + t);
}
if (!/max_engine_force/.test(vp)) fail('vehicle_physics: missing per-type engine force');
if (!/is_action_pressed\("handbrake"\)/.test(vp)) fail('vehicle_physics: handbrake not read');
if (!/reverse_max/.test(vp)) fail('vehicle_physics: missing reverse behaviour');
if (!/func get_camera_anchor/.test(vp)) fail('vehicle_physics: missing get_camera_anchor (FPP)');
if (!/func get_exit_position/.test(vp)) fail('vehicle_physics: missing get_exit_position');
if (!/func get_enter_radius/.test(vp)) fail('vehicle_physics: missing get_enter_radius');
if (!/_keep_motorcycle_upright/.test(vp)) fail('vehicle_physics: motorcycle upright stabilisation missing');
if (!/wheel\.rotation\.y\s*=/.test(vp)) fail('vehicle_physics: visible wheels must steer');
if (!/mesh\.rotation\.x\s*=/.test(vp)) fail('vehicle_physics: visible wheels must spin');

// Camera FPP / TPP
const cam = read('scripts/third_person_camera.gd');
if (!/var first_person: bool/.test(cam)) fail('camera: missing first_person mode');
if (!/func toggle_view/.test(cam)) fail('camera: missing toggle_view');
if (!/func _update_first_person/.test(cam)) fail('camera: missing first-person update');
if (!/get_camera_anchor/.test(cam)) fail('camera: FPP must use the vehicle camera anchor');
if (!/is_in_group\("vehicles"\)/.test(cam)) fail('camera: missing vehicle chase behaviour');
if (!/camera_toggle/.test(cam)) fail('camera: camera_toggle input not handled');
if (!/_apply_player_visibility/.test(cam)) fail('camera: player model not hidden in FPP');

// Player enter/exit
const p = read('scripts/player_controller.gd');
if (!/get_nodes_in_group\("vehicles"\)/.test(p)) fail('player: must find the nearest vehicle to enter');
if (!/collision_layer = 0/.test(p)) fail('player: collider must be disabled while driving');
if (!/get_exit_position/.test(p)) fail('player: must use the vehicle exit position');
if (!/collision_layer = 1/.test(p)) fail('player: collider must be restored after exiting');

// Steering wheel / handlebar for FPP instruments
const carTscn = read('scenes/vehicle/car.tscn');
if (!/\[node name="SteeringWheel"/.test(carTscn)) fail('car.tscn: missing SteeringWheel for FPP');
if (!/SteeringWheelSpin/.test(carTscn)) fail('car.tscn: missing steering wheel spin node');
const rickTscn = read('scenes/vehicle/rickshaw.tscn');
if (!/\[node name="Handlebar"/.test(rickTscn)) fail('rickshaw.tscn: missing Handlebar for FPP');
const truckTscn = read('scenes/vehicle/truck.tscn');
if (!/\[node name="SteeringWheel"/.test(truckTscn)) fail('truck.tscn: missing SteeringWheel for FPP');

// Landmark has drivable car + motorcycle
const lm = read('scenes/environment/landmarks/shaheed_minar_road.tscn');
if (!/scenes\/vehicle\/car\.tscn/.test(lm)) fail('landmark: missing drivable car instance');
if (!/scenes\/vehicle\/motorcycle\.tscn/.test(lm)) fail('landmark: missing drivable motorcycle instance');

// Streaming reserves the landmark area
const es = read('scripts/environment_streaming_enhanced.gd');
if (!/LANDMARK_BOX/.test(es)) fail('environment streaming: landmark area not reserved');

if (bad === 0) console.log('DRIVING FEATURE CHECK OK');
process.exit(bad === 0 ? 0 : 1);
