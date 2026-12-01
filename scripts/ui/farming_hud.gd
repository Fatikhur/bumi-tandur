class_name FarmingHUD
extends CanvasLayer
## Top-left HUD displaying date/season/clock, selected item, and farming feedback.

const PlayerFarmingScript := preload("res://scripts/player/player_farming.gd")

@onready var day_label: Label = $TopLeft/Panel/Margin/VBox/DayLabel
@onready var tool_label: Label = $TopLeft/Panel/Margin/VBox/ToolLabel
@onready var harvest_label: Label = $TopLeft/Panel/Margin/VBox/HarvestLabel


func _ready() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.time_changed.connect(_on_time_or_date_changed)
		tm.day_started.connect(_on_day_started)
		_refresh_date_time()

	var fm: Node = get_node_or_null("/root/FarmingManager")
	if fm != null:
		fm.crop_harvested.connect(_on_crop_harvested)
		fm.action_rejected.connect(_on_action_rejected)

	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.inventory_changed.connect(_refresh_selected_item)
		inv.hotbar_selection_changed.connect(func(_idx: int) -> void: _refresh_selected_item())

	_refresh_selected_item()
	harvest_label.text = "[F] Pakai/Panen  |  [I] Tas  |  [N] +Hari"


func bind_farming(_player_farming: PlayerFarmingScript) -> void:
	_refresh_selected_item()


func _refresh_selected_item() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return
	var item = inv.get_selected_item()
	if item == null:
		tool_label.text = "Slot %d: (Kosong)" % (inv.selected_hotbar_index + 1)
	else:
		var slot_data: Dictionary = inv.get_selected_slot()
		var qty: int = slot_data["quantity"]
		if qty > 1:
			tool_label.text = "Dipilih: %s (x%d)" % [item.item_name, qty]
		else:
			tool_label.text = "Dipilih: %s" % item.item_name


func _on_time_or_date_changed(_hour: int, _minute: int) -> void:
	_refresh_date_time()


func _on_day_started(_day: int, _season_id: String, _year: int) -> void:
	_refresh_date_time()


func _refresh_date_time() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		day_label.text = "%s  |  %s" % [tm.get_formatted_date(), tm.get_formatted_time()]


func _on_crop_harvested(crop_data: Resource) -> void:
	var crop_name: String = "Tanaman"
	if crop_data != null and "crop_name" in crop_data:
		crop_name = crop_data.crop_name
	harvest_label.add_theme_color_override("font_color", Color(0.78, 0.9, 0.72, 1))
	harvest_label.text = "Panen masuk tas: +1 %s" % crop_name


func _on_action_rejected(reason: String) -> void:
	harvest_label.add_theme_color_override("font_color", Color(0.98, 0.62, 0.52, 1))
	harvest_label.text = reason
