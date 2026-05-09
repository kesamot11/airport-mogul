class_name Building
extends Node3D

@export var def_id: String = ""
@export var footprint: Vector2i = Vector2i(1, 1)
var grid_pos: Vector2i = Vector2i(-1, -1)

func park_world_pos() -> Vector3:
	var tw := Grid.tile_to_world(grid_pos.x, grid_pos.y)
	tw.x += (footprint.x - 1) * Grid.TILE * 0.5
	tw.z += (footprint.y - 1) * Grid.TILE * 0.5
	return tw

# Where a plane stops to enter this building (south side, toward runway = +z)
func entry_world_pos() -> Vector3:
	var c := park_world_pos()
	c.z += footprint.y * Grid.TILE * 0.5 + 1.5
	return c
