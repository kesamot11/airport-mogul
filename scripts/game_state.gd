extends Node

signal coins_changed(new_value: int)

const SAVE_PATH := "user://save.json"
const STARTING_COINS := 1500

var coins: int = STARTING_COINS

func _ready() -> void:
	load_game()

func add_coins(amount: int) -> void:
	coins += amount
	coins_changed.emit(coins)
	save_game()

func save_game() -> void:
	var data := {"coins": coins}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary and parsed.has("coins"):
		coins = int(parsed["coins"])
		coins_changed.emit(coins)
