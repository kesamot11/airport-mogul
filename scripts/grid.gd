class_name Grid
extends RefCounted

const COLS := 16
const ROWS := 12
const TILE := 2.0

# 2D array [col][row] -> Node (building) or null
var occupancy: Array = []

func _init() -> void:
	occupancy.resize(COLS)
	for c in range(COLS):
		var col_arr: Array = []
		col_arr.resize(ROWS)
		for r in range(ROWS):
			col_arr[r] = null
		occupancy[c] = col_arr

static func tile_to_world(col: int, row: int) -> Vector3:
	var x := col * TILE - COLS * TILE * 0.5 + TILE * 0.5
	var z := row * TILE - ROWS * TILE * 0.5 + TILE * 0.5
	return Vector3(x, 0.0, z)

static func world_to_tile(world: Vector3) -> Vector2i:
	var col: int = int(floor((world.x + COLS * TILE * 0.5) / TILE))
	var row: int = int(floor((world.z + ROWS * TILE * 0.5) / TILE))
	return Vector2i(col, row)

func in_bounds(col: int, row: int, w: int, h: int) -> bool:
	return col >= 0 and row >= 0 and col + w <= COLS and row + h <= ROWS

func is_free(col: int, row: int, w: int, h: int) -> bool:
	if not in_bounds(col, row, w, h):
		return false
	for dc in range(w):
		for dr in range(h):
			if occupancy[col + dc][row + dr] != null:
				return false
	return true

func place(col: int, row: int, w: int, h: int, building: Node) -> void:
	for dc in range(w):
		for dr in range(h):
			occupancy[col + dc][row + dr] = building
