class_name FarmingHUD
extends CanvasLayer
## Top-left proportional Clock/Weather/Money widget + Tool box + Top-center AreaBanner.

const PlayerFarmingScript := preload("res://scripts/player/player_farming.gd")
const WEATHER_TEX_PATH: String = "res://assets/ui/weather_icons.png"

@onready var weather_icon: TextureRect = $Root/TopLeftStack/WidgetPanel/Margin/VBox/TopRow/WeatherBox/WeatherIcon
@onready var date_label: Label = $Root/TopLeftStack/WidgetPanel/Margin/VBox/TopRow/DateCol/DateLabel
@onready var time_label: Label = $Root/TopLeftStack/WidgetPanel/Margin/VBox/TopRow/DateCol/TimeLabel
@onready var money_label: Label = $Root/TopLeftStack/WidgetPanel/Margin/VBox/MoneyBox/MoneyMargin/MoneyLabel
@onready var hp_label: Label = $Root/TopLeftStack/WidgetPanel/Margin/VBox/HPRow/HPLabel
@onready var hp_bar: ProgressBar = $Root/TopLeftStack/WidgetPanel/Margin/VBox/HPRow/HPBar
@onready var tool_label: Label = $Root/TopLeftStack/ToolPanel/Margin/VBox/ToolLabel
@onready var harvest_label: Label = $Root/TopLeftStack/ToolPanel/Margin/VBox/HarvestLabel
@onready var area_banner: PanelContainer = $Root/AreaBanner
@onready var area_label: Label = $Root/AreaBanner/Margin/AreaLabel
@onready var quest_tracker_panel: PanelContainer = $Root/TopLeftStack/QuestTrackerPanel
@onready var quest_list_vbox: VBoxContainer = $Root/TopLeftStack/QuestTrackerPanel/Margin/VBox/ListVBox

var _weather_tex: Texture2D
var _banner_tween: Tween


func _ready() -> void:
	if ResourceLoader.exists(WEATHER_TEX_PATH):
		_weather_tex = load(WEATHER_TEX_PATH) as Texture2D

	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.time_changed.connect(_on_time_or_date_changed)
		tm.day_started.connect(_on_day_started)
		tm.weather_changed.connect(func(_w: int) -> void: _refresh_weather())
		_refresh_date_time()
		_refresh_weather()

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

	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm != null and qm.has_signal("quest_updated"):
		qm.quest_updated.connect(func(_qid: String) -> void: _refresh_quest_tracker())
		if qm.has_signal("quest_completed"):
			qm.quest_completed.connect(_on_quest_completed)
		_refresh_quest_tracker()
	_refresh_money()

	_refresh_selected_item()
	harvest_label.text = "[F] Pakai [I] Tas [V] Peta"


func bind_farming(_player_farming: PlayerFarmingScript) -> void:
	_refresh_selected_item()


func bind_health(health_comp: Node) -> void:
	if health_comp == null:
		return
	if health_comp.has_signal("health_changed"):
		health_comp.health_changed.connect(_on_player_health_changed)
	if "current_hp" in health_comp and "max_hp" in health_comp:
		_on_player_health_changed(health_comp.current_hp, health_comp.max_hp)


func _on_player_health_changed(current: int, max_val: int) -> void:
	if hp_label != null:
		hp_label.text = "HP %d/%d" % [current, max_val]
	if hp_bar != null:
		hp_bar.max_value = max_val
		hp_bar.value = current


func show_area_banner(area_name: String) -> void:
	if area_banner == null or area_label == null:
		return
	area_label.text = area_name
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	area_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(area_banner, "modulate:a", 1.0, 0.25)
	_banner_tween.tween_interval(2.0)
	_banner_tween.tween_property(area_banner, "modulate:a", 0.0, 0.45)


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


func _refresh_weather() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or weather_icon == null or _weather_tex == null:
		return
	var atlas := AtlasTexture.new()
	atlas.atlas = _weather_tex
	atlas.region = Rect2(int(tm.current_weather) * 16, 0, 16, 16)
	weather_icon.texture = atlas


func _refresh_money() -> void:
	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null and money_label != null:
		money_label.text = "G   %d" % econ.money


func _on_time_or_date_changed(_hour: int, _minute: int) -> void:
	_refresh_date_time()


func _on_day_started(_day: int, _season_id: String, _year: int) -> void:
	_refresh_date_time()
	_refresh_weather()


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
	harvest_label.text = "Panen: +1 %s" % crop_name


func _on_action_rejected(reason: String) -> void:
	harvest_label.add_theme_color_override("font_color", Color(0.72, 0.16, 0.12, 1))
	harvest_label.text = reason


func _refresh_quest_tracker() -> void:
	if quest_tracker_panel == null or quest_list_vbox == null:
		return
	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm == null:
		quest_tracker_panel.visible = false
		return

	for child in quest_list_vbox.get_children():
		child.queue_free()

	var active_count: int = 0
	for q in qm.get_all_quests():
		var st: int = qm.get_status(q.quest_id)
		if st != 1 and st != 2: # ACCEPTED or COMPLETED (ready to claim)
			continue
		active_count += 1
		var prog: int = qm.get_progress(q.quest_id)
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 8)
		if st == 2:
			lbl.add_theme_color_override("font_color", Color(0.56, 0.96, 0.56, 1))
			lbl.text = "✓ %s (Siap Klaim!)" % q.title
		else:
			lbl.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88, 1))
			lbl.text = "◆ %s (%d/%d)" % [q.title, prog, q.target_count]
		quest_list_vbox.add_child(lbl)

	quest_tracker_panel.visible = (active_count > 0)


func _on_quest_completed(quest_id: String) -> void:
	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm == null:
		return
	var q = qm.get_quest_data(quest_id)
	if q != null:
		show_area_banner("Quest Selesai: %s!" % q.title)
