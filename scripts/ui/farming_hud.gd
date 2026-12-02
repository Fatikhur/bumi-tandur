class_name FarmingHUD
extends CanvasLayer
## Top-right Stardew-style wooden/parchment Clock, Season & Money widget + compact status pill.

const PlayerFarmingScript := preload("res://scripts/player/player_farming.gd")

@onready var date_label: Label = $TopRight/WidgetPanel/Margin/VBox/DateLabel
@onready var time_label: Label = $TopRight/WidgetPanel/Margin/VBox/TimeLabel
@onready var money_label: Label = $TopRight/WidgetPanel/Margin/VBox/MoneyBox/MoneyMargin/MoneyLabel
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

	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null:
		econ.money_changed.connect(func(_amt: int) -> void: _refresh_money())
	_refresh_money()

	_refresh_selected_item()
	harvest_label.text = "[F] Pakai  [I] Tas  [Esc] Menu"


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
		tool_label.text = "Dipilih: %s (x%d)" % [item.item_name, qty] if qty > 1 else "Dipilih: %s" % item.item_name


func _refresh_money() -> void:
	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null and money_label != null:
		money_label.text = "G   %d" % econ.money


func _on_time_or_date_changed(_hour: int, _minute: int) -> void:
	_refresh_date_time()


func _on_day_started(_day: int, _season_id: String, _year: int) -> void:
	_refresh_date_time()


func _refresh_date_time() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null:
		return
	var s_data = tm.get_current_season_data()
	var s_name: String = s_data.display_name if s_data != null else "Spring"
	date_label.text = "%s • Hari %d" % [s_name, tm.current_day]
	time_label.text = "%s • Th %d" % [tm.get_formatted_time(), tm.current_year]


func _on_crop_harvested(crop_data: Resource) -> void:
	var crop_name: String = "Tanaman"
	if crop_data != null and "crop_name" in crop_data:
		crop_name = crop_data.crop_name
	harvest_label.add_theme_color_override("font_color", Color(0.2, 0.45, 0.16, 1))
	harvest_label.text = "Panen masuk tas: +1 %s" % crop_name


func _on_action_rejected(reason: String) -> void:
	harvest_label.add_theme_color_override("font_color", Color(0.72, 0.16, 0.12, 1))
	harvest_label.text = reason
