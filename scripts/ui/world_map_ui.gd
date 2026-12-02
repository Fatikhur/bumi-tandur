class_name WorldMapUI
extends CanvasLayer
## Displays the connected world map of Bumi Tandur and highlights the player's current area.

signal opened
signal closed

const WorldRegistryScript := preload("res://scripts/world/world_registry.gd")

@onready var panel: PanelContainer = $Center/Panel
@onready var current_loc_label: Label = $Center/Panel/Margin/VBox/CurrentLocLabel
@onready var cards_container: Node = $Center/Panel/Margin/VBox/MapBg/MapCanvas

var _current_scene_path: String = "res://scenes/world/farm_world.tscn"
var _node_cards: Dictionary = {} # location_id -> PanelContainer


func _ready() -> void:
	layer = 12
	panel.visible = false
	_build_map_nodes()


func is_open() -> bool:
	return panel.visible


func set_current_scene(scene_path: String) -> void:
	_current_scene_path = scene_path
	if panel.visible:
		_refresh()


func open(current_scene_path: String = "") -> void:
	if not current_scene_path.is_empty():
		_current_scene_path = current_scene_path
	panel.visible = true
	_refresh()
	opened.emit()


func close() -> void:
	if not panel.visible:
		return
	panel.visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed("toggle_map") or event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _build_map_nodes() -> void:
	for loc in WorldRegistryScript.LOCATIONS:
		var card := PanelContainer.new()
		var gx: float = float(loc["grid_pos"].x)
		var gy: float = float(loc["grid_pos"].y)
		card.position = Vector2(gx * 108.0 + 6.0, gy * 58.0 + 6.0)
		card.custom_minimum_size = Vector2(96, 46)

		var vbox := VBoxContainer.new()
		vbox.name = "CardVBox"
		vbox.add_theme_constant_override("separation", 1)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(vbox)

		var title := Label.new()
		title.name = "Title"
		title.text = loc["name"]
		title.add_theme_font_size_override("font_size", 9)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(title)

		var sub := Label.new()
		sub.name = "Sub"
		sub.text = loc["subtitle"]
		sub.add_theme_font_size_override("font_size", 7)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(sub)

		cards_container.add_child(card)
		_node_cards[loc["id"]] = card


func _refresh() -> void:
	var active_loc: Dictionary = WorldRegistryScript.get_location_by_scene(_current_scene_path)
	var active_id: String = str(active_loc.get("id", "farm"))
	current_loc_label.text = "Lokasi Saat Ini: %s" % str(active_loc.get("name", "Lahan Pertanian"))

	for loc in WorldRegistryScript.LOCATIONS:
		var id: String = loc["id"]
		if not _node_cards.has(id):
			continue
		var card: PanelContainer = _node_cards[id]
		var is_active: bool = (id == active_id)

		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.76, 0.44, 0.16, 1.0) if is_active else Color(0.92, 0.81, 0.58, 0.92)
		style.border_width_left = 2 if is_active else 1
		style.border_width_top = 2 if is_active else 1
		style.border_width_right = 2 if is_active else 1
		style.border_width_bottom = 2 if is_active else 1
		style.border_color = Color(0.86, 0.2, 0.14, 1.0) if is_active else Color(0.58, 0.36, 0.18, 0.9)
		style.corner_radius_top_left = 3
		style.corner_radius_top_right = 3
		style.corner_radius_bottom_right = 3
		style.corner_radius_bottom_left = 3
		card.add_theme_stylebox_override("panel", style)

		var title: Label = card.get_node("CardVBox/Title") as Label
		var sub: Label = card.get_node("CardVBox/Sub") as Label
		if title != null:
			title.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86, 1.0) if is_active else Color(0.28, 0.14, 0.05, 1.0))
		if sub != null:
			sub.add_theme_color_override("font_color", Color(0.96, 0.9, 0.76, 0.95) if is_active else Color(0.42, 0.26, 0.12, 0.9))
