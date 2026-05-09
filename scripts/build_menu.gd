extends Control

signal build_requested(def_id: String)

@onready var hbox: HBoxContainer = $Panel/HBox

var _buttons: Array = []  # [{btn: Button, def: BuildingDef}]

func _ready() -> void:
	for c in hbox.get_children():
		c.queue_free()
	await get_tree().process_frame
	for d in BuildingCatalog.defs:
		var btn := Button.new()
		btn.text = "%s\n$%d" % [d.display_name, d.cost]
		btn.custom_minimum_size = Vector2(120, 70)
		var local_id: String = d.id
		btn.pressed.connect(func(): build_requested.emit(local_id))
		hbox.add_child(btn)
		_buttons.append({"btn": btn, "def": d})
	GameState.coins_changed.connect(_refresh_affordability)
	_refresh_affordability(GameState.coins)

func _refresh_affordability(coins: int) -> void:
	for entry in _buttons:
		entry.btn.disabled = coins < entry.def.cost
