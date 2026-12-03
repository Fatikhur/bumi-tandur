extends Node
## Global slot-based inventory & item registry for Bumi Tandur.
## Autoloaded as InventoryManager so items persist across scenes and connect to Farming/Shop.

const ItemDataScript := preload("res://scripts/inventory/item_data.gd")

signal inventory_changed
signal storage_changed
signal hotbar_selection_changed(slot_index: int)
signal item_added(item_id: String, amount: int)

const SLOT_COUNT: int = 16
const STORAGE_SLOT_COUNT: int = 16
const HOTBAR_SIZE: int = 6

var slots: Array[Dictionary] = []
var storage_slots: Array[Dictionary] = []
var selected_hotbar_index: int = 0
var _item_registry: Dictionary = {} # String -> ItemData


func _ready() -> void:
	_register_default_items()
	_init_empty_slots()
	_give_starter_items()


func _register_default_items() -> void:
	var paths: Array[String] = [
		"res://data/items/hoe.tres",
		"res://data/items/watering_can.tres",
		"res://data/items/turnip_seed.tres",
		"res://data/items/corn_seed.tres",
		"res://data/items/turnip.tres",
		"res://data/items/corn.tres",
		"res://data/items/fishing_rod.tres",
		"res://data/items/fish_nila.tres",
		"res://data/items/fish_lele.tres",
		"res://data/items/fish_mas.tres",
		"res://data/items/wooden_sword.tres",
		"res://data/items/slime_gel.tres",
		"res://data/items/bat_wing.tres",
		"res://data/items/fantasy_pickaxe.tres",
		"res://data/items/iron_sword.tres",
		"res://data/items/cave_crystal.tres",
		"res://data/items/magic_dust.tres",
		"res://data/items/health_potion.tres",
	]
	for path in paths:
		var res: Resource = load(path)
		if res is ItemDataScript and not res.item_id.is_empty():
			_item_registry[res.item_id] = res


func _init_empty_slots() -> void:
	slots.clear()
	for i in range(SLOT_COUNT):
		slots.append({"item_id": "", "quantity": 0})
	storage_slots.clear()
	for i in range(STORAGE_SLOT_COUNT):
		storage_slots.append({"item_id": "", "quantity": 0})


func _give_starter_items() -> void:
	add_item("hoe", 1)
	add_item("watering_can", 1)
	add_item("turnip_seed", 5)
	add_item("corn_seed", 3)
	add_item("fishing_rod", 1)
	add_item("wooden_sword", 1)
	add_item("health_potion", 2)


func get_item_data(item_id: String) -> ItemDataScript:
	return _item_registry.get(item_id, null) as ItemDataScript


func get_all_item_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in _item_registry.keys():
		ids.append(str(key))
	return ids


## Adds up to `amount` of `item_id`. Returns leftover amount that could not fit.
func add_item(item_id: String, amount: int = 1) -> int:
	if amount <= 0 or not _item_registry.has(item_id):
		return amount

	var data: ItemDataScript = get_item_data(item_id)
	var remaining: int = amount

	# 1. Stack onto existing matching slots first.
	for slot in slots:
		if slot["item_id"] == item_id and slot["quantity"] < data.max_stack:
			var space: int = data.max_stack - slot["quantity"]
			var to_add: int = mini(space, remaining)
			slot["quantity"] += to_add
			remaining -= to_add
			if remaining <= 0:
				break

	# 2. Fill empty slots.
	if remaining > 0:
		for slot in slots:
			if slot["item_id"].is_empty():
				var to_add: int = mini(data.max_stack, remaining)
				slot["item_id"] = item_id
				slot["quantity"] = to_add
				remaining -= to_add
				if remaining <= 0:
					break

	var added: int = amount - remaining
	if added > 0:
		item_added.emit(item_id, added)
		inventory_changed.emit()
	return remaining


func has_item(item_id: String, amount: int = 1) -> bool:
	return get_item_count(item_id) >= amount


func get_item_count(item_id: String) -> int:
	var total: int = 0
	for slot in slots:
		if slot["item_id"] == item_id:
			total += slot["quantity"]
	return total


func remove_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or not has_item(item_id, amount):
		return false

	var remaining: int = amount
	for slot in slots:
		if slot["item_id"] == item_id:
			var take: int = mini(slot["quantity"], remaining)
			slot["quantity"] -= take
			remaining -= take
			if slot["quantity"] <= 0:
				slot["item_id"] = ""
				slot["quantity"] = 0
			if remaining <= 0:
				break

	inventory_changed.emit()
	return true


func remove_from_slot(slot_index: int, amount: int = 1) -> bool:
	if slot_index < 0 or slot_index >= slots.size() or amount <= 0:
		return false
	var slot: Dictionary = slots[slot_index]
	if slot["item_id"].is_empty() or slot["quantity"] < amount:
		return false

	slot["quantity"] -= amount
	if slot["quantity"] <= 0:
		slot["item_id"] = ""
		slot["quantity"] = 0
	inventory_changed.emit()
	return true


func select_hotbar_slot(index: int) -> void:
	var clamped: int = clampi(index, 0, HOTBAR_SIZE - 1)
	if clamped != selected_hotbar_index:
		selected_hotbar_index = clamped
		hotbar_selection_changed.emit(selected_hotbar_index)


func get_selected_hotbar_item() -> Dictionary:
	if selected_hotbar_index < 0 or selected_hotbar_index >= slots.size():
		return {}
	return slots[selected_hotbar_index]


func swap_slots(index_a: int, index_b: int) -> void:
	if index_a < 0 or index_a >= slots.size() or index_b < 0 or index_b >= slots.size():
		return
	if index_a == index_b:
		return
	var temp: Dictionary = slots[index_a]
	slots[index_a] = slots[index_b]
	slots[index_b] = temp
	inventory_changed.emit()


## Transfers the entire stack at `from_idx` between Bag (`slots`) and Chest (`storage_slots`).
func transfer_slot(from_bag: bool, from_idx: int) -> bool:
	var src: Array[Dictionary] = slots if from_bag else storage_slots
	var dst: Array[Dictionary] = storage_slots if from_bag else slots
	if from_idx < 0 or from_idx >= src.size():
		return false
	var src_slot: Dictionary = src[from_idx]
	var item_id: String = src_slot["item_id"]
	var qty: int = src_slot["quantity"]
	if item_id.is_empty() or qty <= 0:
		return false

	var data: ItemDataScript = get_item_data(item_id)
	if data == null:
		return false

	var remaining: int = qty
	for d_slot in dst:
		if d_slot["item_id"] == item_id and d_slot["quantity"] < data.max_stack:
			var space: int = data.max_stack - d_slot["quantity"]
			var move: int = mini(space, remaining)
			d_slot["quantity"] += move
			remaining -= move
			if remaining <= 0:
				break
	if remaining > 0:
		for d_slot in dst:
			if d_slot["item_id"].is_empty():
				var move: int = mini(data.max_stack, remaining)
				d_slot["item_id"] = item_id
				d_slot["quantity"] = move
				remaining -= move
				if remaining <= 0:
					break

	if remaining == qty:
		return false

	if remaining <= 0:
		src_slot["item_id"] = ""
		src_slot["quantity"] = 0
	else:
		src_slot["quantity"] = remaining

	inventory_changed.emit()
	storage_changed.emit()
	return true


func get_selected_slot() -> Dictionary:
	if selected_hotbar_index < 0 or selected_hotbar_index >= slots.size():
		return {"item_id": "", "quantity": 0}
	return slots[selected_hotbar_index]


func get_selected_item() -> ItemDataScript:
	var slot: Dictionary = get_selected_slot()
	if slot["item_id"].is_empty():
		return null
	return get_item_data(slot["item_id"])
