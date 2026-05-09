extends Node3D

@export var pan_speed: float = 22.0
@export var zoom_min: float = 14.0
@export var zoom_max: float = 50.0
@export var zoom_step: float = 2.5
@export var bounds: Vector2 = Vector2(20.0, 14.0)
@export var drag_threshold: float = 4.0  # pixels of motion before a click becomes a drag

@onready var camera: Camera3D = $Camera3D

# Drag state for left-mouse pan: 0 = idle, 1 = armed (mouse down, no drag yet), 2 = panning
var _drag_state: int = 0
var _drag_total: float = 0.0
var _pan_right_xz: Vector3 = Vector3.RIGHT
var _pan_up_xz: Vector3 = Vector3.FORWARD

func _ready() -> void:
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 28.0
	camera.position = Vector3(14.0, 18.0, 14.0)
	camera.look_at(global_position, Vector3.UP)
	camera.current = true
	# Pre-compute world-space "screen right" / "screen up" projected to the XZ plane,
	# so a screen-space mouse delta can become a ground-plane pan vector directly.
	var cam_basis := camera.global_transform.basis
	var right := cam_basis.x
	right.y = 0.0
	if right.length_squared() > 0.001:
		_pan_right_xz = right.normalized()
	var up := cam_basis.y
	up.y = 0.0
	if up.length_squared() > 0.001:
		_pan_up_xz = up.normalized()

func _process(delta: float) -> void:
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.z += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if dir != Vector3.ZERO:
		dir = dir.normalized()
		var p := global_position + dir * pan_speed * delta
		p.x = clamp(p.x, -bounds.x, bounds.x)
		p.z = clamp(p.z, -bounds.y, bounds.y)
		global_position = p

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			# Press only "arms" — actual panning starts after enough motion.
			# Other handlers (UI, plane click, placement) consume their own clicks
			# via set_input_as_handled, so reaching here means we're on empty ground.
			if event.pressed:
				_drag_state = 1
				_drag_total = 0.0
			else:
				_drag_state = 0
		elif event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				camera.size = max(zoom_min, camera.size - zoom_step)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				camera.size = min(zoom_max, camera.size + zoom_step)
	elif event is InputEventMouseMotion and _drag_state > 0:
		if _drag_state == 1:
			_drag_total += event.relative.length()
			if _drag_total >= drag_threshold:
				_drag_state = 2
		if _drag_state == 2:
			var vp_size := get_viewport().get_visible_rect().size
			if vp_size.y < 1.0:
				return
			var world_per_pixel := camera.size / vp_size.y
			var d: Vector2 = event.relative * world_per_pixel
			# Push-view: drag in the direction you want to scroll.
			var pan := _pan_right_xz * d.x - _pan_up_xz * d.y
			var new_pos := global_position + pan
			new_pos.x = clamp(new_pos.x, -bounds.x, bounds.x)
			new_pos.z = clamp(new_pos.z, -bounds.y, bounds.y)
			global_position = new_pos
