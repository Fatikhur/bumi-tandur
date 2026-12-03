class_name PlayerFarming
extends Node
## Modular farming controller for Player: selects hotbar slots via InventoryManager,
## highlights target soil, and executes till, plant (consuming seed), water, and harvest (adding crop).

const PlayerScript := preload("res://scripts/player/player.gd")
const FarmPlotScript := preload("res://scripts/farming/farm_plot.gd")
const ItemDataScript := preload("res://scripts/inventory/item_data.gd")

var _player: PlayerScript


func _ready() -> void:
	_player = get_parent() as PlayerScript


func _process(_delta: float) -> void:
	var plot: FarmPlotScript = _get_farm_plot()
	if plot != null and _player != null:
		plot.update_highlight(_get_target_world_pos())


func _unhandled_input(event: InputEvent) -> void:
	if _player != null and not _player.is_physics_processing():
		return

	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		for i in range(6):
			if event.is_action_pressed("tool_%d" % (i + 1)):
				inv.select_hotbar_slot(i)
				return

	if event.is_action_pressed("use_tool"):
		if _is_weapon_selected():
			return
		_use_active_tool()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("debug_next_day"):
		var tm: Node = get_node_or_null("/root/TimeManager")
		if tm != null:
			tm.advance_day()
		get_viewport().set_input_as_handled()


func _is_weapon_selected() -> bool:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return false
	var slot: Dictionary = inv.get_selected_hotbar_item()
	var item_id: String = str(slot.get("item_id", ""))
	if item_id.is_empty():
		return false
	var data = inv.get_item_data(item_id)
	return data != null and (int(data.category) == ItemDataScript.Category.WEAPON or int(data.category) == ItemDataScript.Category.CONSUMABLE)


func _get_target_world_pos() -> Vector2:
	if _player == null:
		return Vector2.ZERO
	return _player.global_position + _player.facing_direction * 12.0


func _use_active_tool() -> void:
	if _player == null or _player.is_performing_action():
		return
	var plot: FarmPlotScript = _get_farm_plot()
	var fm: Node = get_node_or_null("/root/FarmingManager")
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if plot == null or fm == null or inv == null:
		return

	var cell: Vector2i = plot.world_to_cell(_get_target_world_pos())
	if not fm.is_farmable(cell):
		return

	# Always allow harvesting mature crops first when pressing use_tool.
	if fm.can_harvest(cell):
		var harvested: Resource = fm.harvest_crop(cell)
		if harvested != null:
			inv.add_item(harvested.crop_id, 1)
			_player.play_action("harvest")
			plot.play_fx(cell, "harvest")
			_play_sfx("harvest")
		return

	var item: ItemDataScript = inv.get_selected_item()
	if item == null:
		return

	if item.item_id == "hoe":
		if fm.till_soil(cell):
			_player.play_action("hoe")
			plot.play_fx(cell, "hoe")
			_play_sfx("hoe")
	elif item.item_id == "watering_can":
		if fm.water_soil(cell):
			_player.play_action("water")
			plot.play_fx(cell, "water")
			_play_sfx("water")
	elif item.category == ItemDataScript.Category.SEED and not item.crop_id.is_empty():
		if fm.plant_seed(cell, item.crop_id):
			inv.remove_from_slot(inv.selected_hotbar_index, 1)
			_player.play_action("plant")
			plot.play_fx(cell, "plant")
			_play_sfx("plant")


func _play_sfx(sfx_name: String) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx(sfx_name)


func _get_farm_plot() -> FarmPlotScript:
	var node: Node = get_tree().get_first_node_in_group("farm_plot")
	if node is FarmPlotScript:
		return node as FarmPlotScript
	return null
