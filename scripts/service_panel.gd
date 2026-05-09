extends PanelContainer

signal closed

const SERVICE_DURATION := 2.5  # seconds for one service to fill

var current_plane: Node = null
var ticking := {"refuel": false, "clean": false, "board": false}

@onready var refuel_bar: ProgressBar = $V/Refuel/Bar
@onready var clean_bar: ProgressBar = $V/Clean/Bar
@onready var board_bar: ProgressBar = $V/Board/Bar
@onready var refuel_btn: Button = $V/Refuel/Btn
@onready var clean_btn: Button = $V/Clean/Btn
@onready var board_btn: Button = $V/Board/Btn
@onready var close_btn: Button = $V/Close

func _ready() -> void:
	refuel_btn.pressed.connect(func(): _start("refuel"))
	clean_btn.pressed.connect(func(): _start("clean"))
	board_btn.pressed.connect(func(): _start("board"))
	close_btn.pressed.connect(func(): closed.emit())
	for bar in [refuel_bar, clean_bar, board_bar]:
		bar.min_value = 0
		bar.max_value = 100

func show_for(plane: Node) -> void:
	current_plane = plane
	ticking = {"refuel": false, "clean": false, "board": false}
	_refresh()
	show()

func _start(svc: String) -> void:
	if current_plane == null:
		return
	if float(current_plane.get(svc)) >= 1.0:
		return
	ticking[svc] = true

func _process(delta: float) -> void:
	if not visible or current_plane == null:
		return
	for svc in ["refuel", "clean", "board"]:
		if ticking[svc]:
			var v: float = float(current_plane.get(svc)) + delta / SERVICE_DURATION
			if v >= 1.0:
				v = 1.0
				ticking[svc] = false
			current_plane.set(svc, v)
	_refresh()
	if current_plane.is_serviced():
		current_plane.depart()
		current_plane = null
		closed.emit()

func _refresh() -> void:
	if current_plane == null:
		return
	refuel_bar.value = float(current_plane.refuel) * 100.0
	clean_bar.value = float(current_plane.clean) * 100.0
	board_bar.value = float(current_plane.board) * 100.0
