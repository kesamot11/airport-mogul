extends Area3D

enum State { INBOUND, PARKED, OUTBOUND, DONE }

signal clicked(plane)
signal departed(plane, payout: int)

const PLANE_MODEL := preload("res://assets/models/airliner.glb")

# Tweak these if the imported model is the wrong size / orientation.
const MODEL_SCALE := 0.05
const MODEL_ROTATION_DEGREES := Vector3(0, 180, 0)
const MODEL_OFFSET := Vector3.ZERO

@export var ground_speed: float = 8.0
@export var air_speed: float = 16.0
@export var taxi_slow_speed: float = 4.0
@export var payout: int = 250

var state: int = State.INBOUND
var path: Array = []
var path_index: int = 0
var depart_path: Array = []

var refuel: float = 0.0
var clean: float = 0.0
var board: float = 0.0

func _ready() -> void:
	_add_visual()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(7.0, 3.0, 6.0)
	col.shape = shape
	add_child(col)
	input_ray_pickable = true
	input_event.connect(_on_input_event)

func _add_visual() -> void:
	var visual := PLANE_MODEL.instantiate()
	visual.scale = Vector3.ONE * MODEL_SCALE
	visual.rotation_degrees = MODEL_ROTATION_DEGREES
	visual.position = MODEL_OFFSET
	add_child(visual)
	_fix_visual(visual)

func _fix_visual(node: Node) -> void:
	if node is MeshInstance3D:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var src_mesh: Mesh = node.mesh
		if src_mesh != null and src_mesh.get_surface_count() > 0:
			var rebuilt := ArrayMesh.new()
			for i in range(src_mesh.get_surface_count()):
				var st := SurfaceTool.new()
				st.create_from(src_mesh, i)
				st.deindex()
				st.generate_normals()
				st.commit(rebuilt)
			node.mesh = rebuilt
			for i in range(rebuilt.get_surface_count()):
				var src = rebuilt.surface_get_material(i)
				if src is StandardMaterial3D:
					var dup: StandardMaterial3D = src.duplicate()
					dup.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
					dup.vertex_color_use_as_albedo = true
					node.set_surface_override_material(i, dup)
	for child in node.get_children():
		_fix_visual(child)

func set_full_path(p: Array) -> void:
	if p.is_empty():
		return
	global_position = p[0]["pos"]
	path = p.slice(1)
	path_index = 0
	state = State.INBOUND
	if path.size() > 0:
		_orient_toward(path[0]["pos"])

func _process(delta: float) -> void:
	if state == State.PARKED or state == State.DONE:
		return
	if path_index >= path.size():
		_on_arrived()
		return
	var wp = path[path_index]
	var target: Vector3 = wp["pos"]
	var speed: float = wp["speed"]
	var to_t: Vector3 = target - global_position
	var dist := to_t.length()
	if dist < 0.001:
		path_index += 1
		if path_index < path.size():
			_orient_toward(path[path_index]["pos"])
		return
	var step := speed * delta
	if step >= dist:
		global_position = target
		path_index += 1
		if path_index < path.size():
			_orient_toward(path[path_index]["pos"])
	else:
		global_position += to_t.normalized() * step

func _on_arrived() -> void:
	if state == State.INBOUND:
		state = State.PARKED
	elif state == State.OUTBOUND:
		state = State.DONE
		departed.emit(self, payout)
		queue_free()

func is_serviced() -> bool:
	return refuel >= 1.0 and clean >= 1.0 and board >= 1.0

func depart() -> void:
	if depart_path.is_empty():
		return
	path = depart_path.duplicate()
	path_index = 0
	state = State.OUTBOUND
	if path.size() > 0:
		_orient_toward(path[0]["pos"])

func _orient_toward(target: Vector3) -> void:
	var look := Vector3(target.x, global_position.y, target.z)
	if (look - global_position).length_squared() > 0.001:
		look_at(look, Vector3.UP)

func _on_input_event(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state == State.PARKED:
			clicked.emit(self)
			get_viewport().set_input_as_handled()
