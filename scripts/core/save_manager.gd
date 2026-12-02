extends Node
## Handles saving and loading complete game state (player position, world, time,
## money, inventory, storage chest, and farming plots) to JSON.

signal game_saved(success: bool)
signal game_loaded

const SAVE_PATH: String = "user://save_bumi_tandur.json"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(
	current_world_path: String = "res://scenes/world/farm_world.tscn",
	player_pos: Vector2 = Vector2(120, 104)
) -> bool:
	var tm: Node = get_node_or_null("/root/TimeManager")
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var fm: Node = get_node_or_null("/root/FarmingManager")
	var econ: Node = get_node_or_null("/root/EconomyManager")

	var data: Dictionary = {
		"version": 2,
		"world_scene": current_world_path,
		"player_position": {"x": player_pos.x, "y": player_pos.y},
		"money": econ.money if econ != null else 100,
		"time": {},
		"inventory": {},
		"farming": {},
	}

	if tm != null:
		data["time"] = {
			"year": tm.current_year,
			"season_index": tm.current_season_index,
			"day": tm.current_day,
			"hour": tm.current_hour,
			"minute": tm.current_minute,
		}

	if inv != null:
		data["inventory"] = {
			"selected_hotbar_index": inv.selected_hotbar_index,
			"slots": inv.slots.duplicate(true),
			"storage_slots": inv.storage_slots.duplicate(true),
		}

	if fm != null:
		var serialized_plots: Dictionary = {}
		for cell in fm.plots.keys():
			var key: String = "%d,%d" % [cell.x, cell.y]
			serialized_plots[key] = fm.plots[cell].duplicate(true)
		data["farming"] = {
			"plots": serialized_plots,
		}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		game_saved.emit(false)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	game_saved.emit(true)
	return true


func load_game() -> Dictionary:
	if not has_save():
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var raw_text: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		return {}
	var data: Dictionary = parsed as Dictionary

	# 1. Restore TimeManager
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null and data.has("time") and data["time"] is Dictionary:
		var t: Dictionary = data["time"]
		tm.current_year = int(t.get("year", 1))
		tm.current_season_index = int(t.get("season_index", 0))
		tm.current_day = int(t.get("day", 1))
		tm.current_hour = int(t.get("hour", 6))
		tm.current_minute = int(t.get("minute", 0))
		tm.season_changed.emit(tm.get_current_season_id())
		tm.time_changed.emit(tm.current_hour, tm.current_minute)
		tm.day_started.emit(tm.current_day, tm.get_current_season_id(), tm.current_year)

	# 2. Restore EconomyManager
	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null and data.has("money"):
		econ.money = maxi(0, int(data["money"]))
		econ.money_changed.emit(econ.money)

	# 3. Restore InventoryManager
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null and data.has("inventory") and data["inventory"] is Dictionary:
		var inv_data: Dictionary = data["inventory"]
		if inv_data.has("slots") and inv_data["slots"] is Array:
			_restore_slot_array(inv.slots, inv_data["slots"])
		if inv_data.has("storage_slots") and inv_data["storage_slots"] is Array:
			_restore_slot_array(inv.storage_slots, inv_data["storage_slots"])
		inv.selected_hotbar_index = clampi(int(inv_data.get("selected_hotbar_index", 0)), 0, inv.HOTBAR_SIZE - 1)
		inv.inventory_changed.emit()
		inv.storage_changed.emit()
		inv.hotbar_selection_changed.emit(inv.selected_hotbar_index)

	# 4. Restore FarmingManager
	var fm: Node = get_node_or_null("/root/FarmingManager")
	if fm != null and data.has("farming") and data["farming"] is Dictionary:
		var f_data: Dictionary = data["farming"]
		if f_data.has("plots") and f_data["plots"] is Dictionary:
			fm.plots.clear()
			var raw_plots: Dictionary = f_data["plots"]
			for key in raw_plots.keys():
				var parts: PackedStringArray = str(key).split(",")
				if parts.size() == 2:
					var cell := Vector2i(int(parts[0]), int(parts[1]))
					var p: Dictionary = raw_plots[key]
					fm.plots[cell] = {
						"tilled": bool(p.get("tilled", false)),
						"watered": bool(p.get("watered", false)),
						"crop_id": str(p.get("crop_id", "")),
						"growth_days": int(p.get("growth_days", 0)),
					}
			fm.plots_refreshed.emit()

	var world_scene: String = str(data.get("world_scene", "res://scenes/world/farm_world.tscn"))
	var pos_dict: Dictionary = data.get("player_position", {"x": 120.0, "y": 104.0})
	var player_pos := Vector2(float(pos_dict.get("x", 120.0)), float(pos_dict.get("y", 104.0)))

	game_loaded.emit()
	return {
		"world_scene": world_scene,
		"player_position": player_pos,
	}


func _restore_slot_array(target: Array[Dictionary], source: Array) -> void:
	for i in range(mini(target.size(), source.size())):
		var s = source[i]
		if s is Dictionary:
			target[i] = {
				"item_id": str(s.get("item_id", "")),
				"quantity": int(s.get("quantity", 0)),
			}
		else:
			target[i] = {"item_id": "", "quantity": 0}
