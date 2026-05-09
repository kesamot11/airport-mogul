extends Node

signal placed(building: Node, def)
signal cancelled

var grid: Grid
var camera: Camera3D
var current_def = null
var ghost: Node = null

func _ready() -> void:
	set_process(false)
	set_process_unhandled_input(false)

func start(def, grid_ref: Grid, cam: Camera3D) -> void:
	cancel()
	if def == null or cam == null or grid_ref == null:
		return
	current_def = def
	grid = grid_ref
	camera = cam
	ghost = load(def.scene_path).instantiate()
	ghost.footprint = def.footprint
	get_parent().add_child(ghost)
	_apply_ghost_visual(ghost)
	set_process(true)
	set_process_unhandled_input(true)

func cancel() -> void:
	if ghost != null:
		ghost.queue_free()
		ghost = null
	current_def = null
	set_process(false)
	set_process_unhandled_input(false)

func _process(_delta: float) -> void:
	if ghost == null or camera == null or current_def == null:
		return
	var tile := _mouse_to_tile()
	var fp: Vector2i = current_def.footprint
	if tile.x < 0:
		return
	var tw := Grid.tile_to_world(tile.x, tile.y)
	tw.x += (fp.x - 1) * Grid.TILE * 0.5
	tw.z += (fp.y - 1) * Grid.TILE * 0.5
	ghost.global_position = tw
	var ok: bool = grid.is_free(tile.x, tile.y, fp.x, fp.y) and GameState.coins >= current_def.cost
	_tint_ghost(ghost, Color(0.4, 1.0, 0.4, 0.55) if ok else Color(1.0, 0.3, 0.3, 0.55))

func _unhandled_input(event: InputEvent) -> void:
	if ghost == null or current_def == null:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var tile := _mouse_to_tile()
			var fp: Vector2i = current_def.footprint
			if tile.x >= 0 and grid.is_free(tile.x, tile.y, fp.x, fp.y) and GameState.coins >= current_def.cost:
				_finalize(tile)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
			cancelled.emit()
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		cancel()
		cancelled.emit()

func _finalize(tile: Vector2i) -> void:
	var def = current_def
	if ghost != null:
		ghost.queue_free()
		ghost = null
	GameState.add_coins(-def.cost)
	var inst = load(def.scene_path).instantiate()
	inst.grid_pos = tile
	inst.def_id = def.id
	inst.footprint = def.footprint
	get_parent().add_child(inst)
	var tw := Grid.tile_to_world(tile.x, tile.y)
	tw.x += (def.footprint.x - 1) * Grid.TILE * 0.5
	tw.z += (def.footprint.y - 1) * Grid.TILE * 0.5
	inst.global_position = tw
	grid.place(tile.x, tile.y, def.footprint.x, def.footprint.y, inst)
	current_def = null
	set_process(false)
	set_process_unhandled_input(false)
	placed.emit(inst, def)

func _mouse_to_tile() -> Vector2i:
	var mouse := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(mouse)
	var dir := camera.project_ray_normal(mouse)
	if abs(dir.y) < 0.0001:
		return Vector2i(-1, -1)
	var t := -from.y / dir.y
	if t < 0.0:
		return Vector2i(-1, -1)
	var hit := from + dir * t
	var tile := Grid.world_to_tile(hit)
	if tile.x < 0 or tile.y < 0 or tile.x >= Grid.COLS or tile.y >= Grid.ROWS:
		return Vector2i(-1, -1)
	return tile

func _apply_ghost_visual(node: Node) -> void:
	if node is MeshInstance3D:
		var mat = node.material_override
		if mat is StandardMaterial3D:
			var dup: StandardMaterial3D = mat.duplicate()
			dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			var c := dup.albedo_color
			c.a = 0.55
			dup.albedo_color = c
			node.material_override = dup
	for child in node.get_children():
		_apply_ghost_visual(child)

func _tint_ghost(node: Node, color: Color) -> void:
	if node is MeshInstance3D:
		var mat = node.material_override
		if mat is StandardMaterial3D:
			mat.albedo_color = color
	for child in node.get_children():
		_tint_ghost(child, color)
