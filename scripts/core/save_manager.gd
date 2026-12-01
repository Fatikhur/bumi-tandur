extends Node
## Handles saving game progress (used by the Diary inside the farmhouse and Milestone 10).

const SAVE_PATH: String = "user://save_bumi_tandur.json"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(current_world_path: String = "res://scenes/world/house_interior.tscn") -> bool:
	var tm: Node = get_node_or_null("/root/TimeManager")
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var fm: Node = get_node_or_null("/root/FarmingManager")

	var data: Dictionary = {
		"version": 1,
		"world_scene": current_world_path,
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
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true
