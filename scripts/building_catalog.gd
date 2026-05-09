extends Node

class BuildingDef:
	var id: String
	var display_name: String
	var cost: int
	var footprint: Vector2i
	var scene_path: String

	func _init(p_id: String, p_name: String, p_cost: int, p_fp: Vector2i, p_scene: String) -> void:
		id = p_id
		display_name = p_name
		cost = p_cost
		footprint = p_fp
		scene_path = p_scene

var defs: Array = []

func _ready() -> void:
	defs.append(BuildingDef.new("taxiway", "Taxiway", 80, Vector2i(1, 1), "res://scenes/buildings/taxiway.tscn"))
	defs.append(BuildingDef.new("runway", "Runway", 1500, Vector2i(6, 2), "res://scenes/buildings/runway.tscn"))
	defs.append(BuildingDef.new("gate", "Gate", 500, Vector2i(2, 2), "res://scenes/buildings/gate.tscn"))
	defs.append(BuildingDef.new("fuel", "Fuel Station", 400, Vector2i(1, 1), "res://scenes/buildings/fuel_station.tscn"))
	defs.append(BuildingDef.new("hangar", "Hangar", 1200, Vector2i(3, 3), "res://scenes/buildings/hangar.tscn"))
	defs.append(BuildingDef.new("tower", "Control Tower", 800, Vector2i(2, 2), "res://scenes/buildings/tower.tscn"))

func get_def(id: String) -> BuildingDef:
	for d in defs:
		if d.id == id:
			return d
	return null
