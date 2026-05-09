extends Building

# Line drawing modes
const LINE_AUTO := 0
const LINE_HORIZONTAL := 1
const LINE_VERTICAL := 2
const LINE_CROSS := 3
# Corner modes — name describes which two edges the curve connects
const LINE_CORNER_WN := 4   # west <-> north
const LINE_CORNER_WS := 5   # west <-> south
const LINE_CORNER_EN := 6   # east <-> north
const LINE_CORNER_ES := 7   # east <-> south

@export var line_mode: int = 0

const LINE_WIDTH := 0.18
const LINE_Y := 0.055
const LINE_OVERHANG := 1.5
const ARC_SEGMENTS := 16

func _ready() -> void:
	_build_mesh()

func rebuild_mesh() -> void:
	for child in get_children().duplicate():
		child.queue_free()
	_build_mesh()

func _build_mesh() -> void:
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.18, 0.19, 0.21)
	asphalt.roughness = 0.85
	var line_mat := StandardMaterial3D.new()
	line_mat.albedo_color = Color(0.95, 0.84, 0.18)
	line_mat.roughness = 0.55

	var w := footprint.x * Grid.TILE
	var d := footprint.y * Grid.TILE

	# Asphalt deck
	var deck := MeshInstance3D.new()
	var dm := BoxMesh.new()
	dm.size = Vector3(w, 0.05, d)
	deck.mesh = dm
	deck.material_override = asphalt
	deck.position = Vector3(0, 0.025, 0)
	add_child(deck)

	var mode: int = line_mode
	if mode == LINE_AUTO:
		if footprint.x == 1 and footprint.y == 1:
			mode = LINE_CROSS
		elif footprint.x >= footprint.y:
			mode = LINE_HORIZONTAL
		else:
			mode = LINE_VERTICAL

	if mode == LINE_HORIZONTAL or mode == LINE_CROSS:
		_add_straight_line(line_mat, true, w + LINE_OVERHANG * 2.0)
	if mode == LINE_VERTICAL or mode == LINE_CROSS:
		_add_straight_line(line_mat, false, d + LINE_OVERHANG * 2.0)
	if mode >= LINE_CORNER_WN and mode <= LINE_CORNER_ES:
		_draw_corner(mode, line_mat)


func _add_straight_line(mat: Material, horizontal: bool, length: float) -> void:
	var line := MeshInstance3D.new()
	var lm := BoxMesh.new()
	if horizontal:
		lm.size = Vector3(length, 0.06, LINE_WIDTH)
	else:
		lm.size = Vector3(LINE_WIDTH, 0.06, length)
	line.mesh = lm
	line.material_override = mat
	line.position = Vector3(0, LINE_Y, 0)
	add_child(line)


func _draw_corner(corner_type: int, mat: Material) -> void:
	var half := Grid.TILE * 0.5
	var center: Vector3
	var start_angle: float
	var end_angle: float
	var ext_dirs: Array  # cardinal directions to extend straight stubs into neighbors

	match corner_type:
		LINE_CORNER_WN:
			center = Vector3(-half, 0, -half)
			start_angle = 0.0
			end_angle = PI / 2.0
			ext_dirs = [Vector3(-1, 0, 0), Vector3(0, 0, -1)]
		LINE_CORNER_WS:
			center = Vector3(-half, 0, half)
			start_angle = -PI / 2.0
			end_angle = 0.0
			ext_dirs = [Vector3(-1, 0, 0), Vector3(0, 0, 1)]
		LINE_CORNER_EN:
			center = Vector3(half, 0, -half)
			start_angle = PI / 2.0
			end_angle = PI
			ext_dirs = [Vector3(1, 0, 0), Vector3(0, 0, -1)]
		LINE_CORNER_ES:
			center = Vector3(half, 0, half)
			start_angle = PI
			end_angle = 3.0 * PI / 2.0
			ext_dirs = [Vector3(1, 0, 0), Vector3(0, 0, 1)]
		_:
			return

	# Draw the arc as a chain of small box segments
	var prev_pos := center + Vector3(cos(start_angle), 0, sin(start_angle)) * half
	for i in range(1, ARC_SEGMENTS + 1):
		var t := float(i) / float(ARC_SEGMENTS)
		var ang: float = lerp(start_angle, end_angle, t)
		var pos := center + Vector3(cos(ang), 0, sin(ang)) * half
		var mid := (prev_pos + pos) * 0.5
		var diff := pos - prev_pos
		var seg_len := diff.length()
		var seg := MeshInstance3D.new()
		var sm := BoxMesh.new()
		# A touch of extra length so adjacent segments overlap and the arc reads as a smooth curve
		sm.size = Vector3(LINE_WIDTH, 0.06, seg_len + 0.04)
		seg.mesh = sm
		seg.material_override = mat
		seg.position = Vector3(mid.x, LINE_Y, mid.z)
		seg.rotation.y = atan2(diff.x, diff.z)
		add_child(seg)
		prev_pos = pos

	# Stub extensions on each connected edge so the curve meets neighbor lines
	for ext_dir in ext_dirs:
		var ext := MeshInstance3D.new()
		var em := BoxMesh.new()
		var ext_pos: Vector3
		if abs(ext_dir.x) > 0.5:
			em.size = Vector3(LINE_OVERHANG, 0.06, LINE_WIDTH)
			ext_pos = Vector3(ext_dir.x * (half + LINE_OVERHANG * 0.5), 0, 0)
		else:
			em.size = Vector3(LINE_WIDTH, 0.06, LINE_OVERHANG)
			ext_pos = Vector3(0, 0, ext_dir.z * (half + LINE_OVERHANG * 0.5))
		ext.mesh = em
		ext.material_override = mat
		ext.position = Vector3(ext_pos.x, LINE_Y, ext_pos.z)
		add_child(ext)
