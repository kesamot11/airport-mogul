extends Node3D

const PLANE_SCENE := preload("res://scenes/plane.tscn")
const SPAWN_INTERVAL := 6.0
const PLANE_GROUND_Y := 0.5
const FLIGHT_ALT := 6.0

# --- Starter airport layout (in world coords) ---
# Runway runs east-west at the south edge of the play area.
# Taxiway runs parallel, north of the runway.
# Two short connectors join the runway ends to the taxiway.
# Gates sit further north, joined to the main taxiway by a short stub.
const RUNWAY_Z := 8.0          # rows 9-10 center
const TAXIWAY_Z := 3.0         # row 7
const CONNECTOR_W_X := -11.0   # col 2 center
const CONNECTOR_E_X := 11.0    # col 13 center

# Approach + departure happens along the runway's east-west axis.
const SPAWN_X := -28.0
const TOUCHDOWN_X := -10.0     # touch down a bit east of the west connector
const RUNWAY_HOLD_X := -11.0   # line up here before takeoff roll
const TAKEOFF_END_X := 11.0    # rotate / lift off near the east connector
const EXIT_X := 28.0

var grid: Grid
var gates: Array = []
var occupied_gates: Dictionary = {}

@onready var coin_label: Label = $UI/HUD/CoinLabel
@onready var service_panel: PanelContainer = $UI/ServicePanel
@onready var build_menu: Control = $UI/BuildMenu
@onready var spawn_timer: Timer = $SpawnTimer
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var placement: Node = $Placement

func _ready() -> void:
	get_viewport().physics_object_picking = true
	grid = Grid.new()
	GameState.coins_changed.connect(_update_coins)
	_update_coins(GameState.coins)
	spawn_timer.wait_time = SPAWN_INTERVAL
	spawn_timer.timeout.connect(_try_spawn)
	spawn_timer.start()
	service_panel.closed.connect(service_panel.hide)
	service_panel.hide()
	build_menu.build_requested.connect(_start_placement)
	placement.placed.connect(_on_building_placed)
	_setup_starter_airport()
	get_tree().create_timer(2.0).timeout.connect(_try_spawn)

func _setup_starter_airport() -> void:
	# Taxiway line modes (must match scripts/buildings/taxiway.gd):
	# 1=horiz, 2=vert, 3=cross, 4=corner_WN, 5=corner_WS, 6=corner_EN, 7=corner_ES
	var TX_HORIZ := 1
	var TX_VERT := 2
	var TX_CORNER_WS := 5
	var TX_CORNER_ES := 7

	# Runway: 12 wide x 2 deep at the south of the field
	_pre_place("res://scenes/buildings/runway.tscn", Vector2i(2, 9), Vector2i(12, 2))
	# Main taxiway: cols 3-12 (10 tiles wide). Corners take cols 2 and 13.
	_pre_place("res://scenes/buildings/taxiway.tscn", Vector2i(3, 7), Vector2i(10, 1), {"line_mode": TX_HORIZ})
	# Curved corners at each end of the main taxiway
	_pre_place("res://scenes/buildings/taxiway.tscn", Vector2i(2, 7), Vector2i(1, 1), {"line_mode": TX_CORNER_ES})
	_pre_place("res://scenes/buildings/taxiway.tscn", Vector2i(13, 7), Vector2i(1, 1), {"line_mode": TX_CORNER_WS})
	# Vertical connectors from corners down to the runway
	_pre_place("res://scenes/buildings/taxiway.tscn", Vector2i(2, 8), Vector2i(1, 1), {"line_mode": TX_VERT})
	_pre_place("res://scenes/buildings/taxiway.tscn", Vector2i(13, 8), Vector2i(1, 1), {"line_mode": TX_VERT})
	# Gate apron stub: 2x1 running north-south to the gate
	_pre_place("res://scenes/buildings/taxiway.tscn", Vector2i(7, 6), Vector2i(2, 1), {"line_mode": TX_VERT})
	# Pre-placed gate
	var gate1 = _pre_place("res://scenes/buildings/gate.tscn", Vector2i(7, 4), Vector2i(2, 2))
	gates.append(gate1)
	occupied_gates[gate1] = false
	# Control tower in the corner so it's visible but out of the way
	_pre_place("res://scenes/buildings/tower.tscn", Vector2i(0, 0), Vector2i(2, 2))

func _pre_place(scene_path: String, tile: Vector2i, footprint: Vector2i, props: Dictionary = {}) -> Node:
	var inst = load(scene_path).instantiate()
	# Set footprint + any extra props BEFORE add_child so the building's _ready() sees them.
	inst.grid_pos = tile
	inst.footprint = footprint
	for key in props:
		inst.set(key, props[key])
	add_child(inst)
	var tw := Grid.tile_to_world(tile.x, tile.y)
	tw.x += (footprint.x - 1) * Grid.TILE * 0.5
	tw.z += (footprint.y - 1) * Grid.TILE * 0.5
	inst.global_position = tw
	for dc in range(footprint.x):
		for dr in range(footprint.y):
			grid.occupancy[tile.x + dc][tile.y + dr] = inst
	return inst

func _update_coins(value: int) -> void:
	coin_label.text = "Coins: %d" % value

func _start_placement(def_id: String) -> void:
	var def = BuildingCatalog.get_def(def_id)
	if def == null:
		return
	placement.start(def, grid, camera)

func _on_building_placed(inst: Node, def) -> void:
	if def.id == "gate":
		gates.append(inst)
		occupied_gates[inst] = false
	# Re-orient any adjacent taxiway tiles so curves/junctions update.
	# Also orient the placed tile itself if it's a taxiway.
	var tile: Vector2i = inst.grid_pos
	var fp: Vector2i = inst.footprint
	if def.id == "taxiway":
		_orient_taxiway_at(tile)
	for dc in range(-1, fp.x + 1):
		for dr in range(-1, fp.y + 1):
			if dc >= 0 and dc < fp.x and dr >= 0 and dr < fp.y:
				continue  # inside the new building's footprint
			var nt := Vector2i(tile.x + dc, tile.y + dr)
			_orient_taxiway_at(nt)

func _orient_taxiway_at(tile: Vector2i) -> void:
	if tile.x < 0 or tile.y < 0 or tile.x >= Grid.COLS or tile.y >= Grid.ROWS:
		return
	var occ = grid.occupancy[tile.x][tile.y]
	if occ == null or occ.def_id != "taxiway":
		return
	var has_n := _is_paved(tile.x, tile.y - 1)
	var has_s := _is_paved(tile.x, tile.y + 1)
	var has_e := _is_paved(tile.x + 1, tile.y)
	var has_w := _is_paved(tile.x - 1, tile.y)
	var count := int(has_n) + int(has_s) + int(has_e) + int(has_w)
	var mode: int = 3  # default: CROSS (no neighbors / 3+ neighbors)
	if count == 2:
		if has_n and has_s:
			mode = 2  # VERTICAL
		elif has_e and has_w:
			mode = 1  # HORIZONTAL
		elif has_n and has_e:
			mode = 6  # CORNER_EN
		elif has_n and has_w:
			mode = 4  # CORNER_WN
		elif has_s and has_e:
			mode = 7  # CORNER_ES
		elif has_s and has_w:
			mode = 5  # CORNER_WS
	elif count == 1:
		if has_n or has_s:
			mode = 2  # VERTICAL
		else:
			mode = 1  # HORIZONTAL
	if occ.line_mode != mode:
		occ.line_mode = mode
		if occ.has_method("rebuild_mesh"):
			occ.rebuild_mesh()

func _is_paved(col: int, row: int) -> bool:
	if col < 0 or row < 0 or col >= Grid.COLS or row >= Grid.ROWS:
		return false
	var occ = grid.occupancy[col][row]
	if occ == null:
		return false
	return occ.def_id == "taxiway" or occ.def_id == "runway" or occ.def_id == "gate"

func _try_spawn() -> void:
	var free_gate: Building = null
	for g in gates:
		if not occupied_gates.get(g, true):
			free_gate = g
			break
	if free_gate == null:
		return
	occupied_gates[free_gate] = true
	var plane := PLANE_SCENE.instantiate()
	add_child(plane)

	var gate_park: Vector3 = free_gate.park_world_pos()
	gate_park.y = PLANE_GROUND_Y
	var gate_entry: Vector3 = free_gate.entry_world_pos()
	gate_entry.y = PLANE_GROUND_Y
	var gate_x: float = gate_park.x
	var apron_z: float = gate_entry.z  # waypoint between gate and main taxiway

	# Approach + landing + taxi to gate.
	# 1) fly in west of map at altitude
	# 2) touch down on runway, roll east
	# 3) exit at east connector, turn north onto taxiway
	# 4) taxi west along taxiway to gate column
	# 5) turn north onto gate stub, slow down to park
	var arrival := [
		{"pos": Vector3(SPAWN_X, FLIGHT_ALT, RUNWAY_Z), "speed": 0.0},
		{"pos": Vector3(TOUCHDOWN_X, PLANE_GROUND_Y, RUNWAY_Z), "speed": plane.air_speed},
		{"pos": Vector3(CONNECTOR_E_X, PLANE_GROUND_Y, RUNWAY_Z), "speed": plane.ground_speed},
		{"pos": Vector3(CONNECTOR_E_X, PLANE_GROUND_Y, TAXIWAY_Z), "speed": plane.taxi_slow_speed},
		{"pos": Vector3(gate_x, PLANE_GROUND_Y, TAXIWAY_Z), "speed": plane.ground_speed},
		{"pos": Vector3(gate_x, PLANE_GROUND_Y, apron_z), "speed": plane.taxi_slow_speed},
		{"pos": gate_park, "speed": plane.taxi_slow_speed},
	]

	# Pushback + taxi to runway + takeoff.
	# 1) leave gate, head south to apron line
	# 2) south to main taxiway, then west to west connector
	# 3) south onto runway hold, line up
	# 4) accelerate east down the runway, rotate, climb out
	var departure := [
		{"pos": Vector3(gate_x, PLANE_GROUND_Y, apron_z), "speed": plane.taxi_slow_speed},
		{"pos": Vector3(gate_x, PLANE_GROUND_Y, TAXIWAY_Z), "speed": plane.ground_speed},
		{"pos": Vector3(CONNECTOR_W_X, PLANE_GROUND_Y, TAXIWAY_Z), "speed": plane.ground_speed},
		{"pos": Vector3(CONNECTOR_W_X, PLANE_GROUND_Y, RUNWAY_Z), "speed": plane.taxi_slow_speed},
		{"pos": Vector3(RUNWAY_HOLD_X, PLANE_GROUND_Y, RUNWAY_Z), "speed": plane.taxi_slow_speed},
		{"pos": Vector3(TAKEOFF_END_X, PLANE_GROUND_Y, RUNWAY_Z), "speed": plane.air_speed},
		{"pos": Vector3(EXIT_X, FLIGHT_ALT, RUNWAY_Z), "speed": plane.air_speed},
	]

	plane.set_full_path(arrival)
	plane.depart_path = departure
	plane.set_meta("gate", free_gate)
	plane.clicked.connect(_on_plane_clicked)
	plane.departed.connect(_on_plane_departed)

func _on_plane_clicked(plane: Node) -> void:
	service_panel.show_for(plane)

func _on_plane_departed(plane: Node, payout: int) -> void:
	var gate = plane.get_meta("gate")
	if gate != null and occupied_gates.has(gate):
		occupied_gates[gate] = false
	GameState.add_coins(payout)
