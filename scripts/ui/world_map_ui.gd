class_name WorldMapUI
extends CanvasLayer
## Displays the illustrated parchment world map of Bumi Tandur with a live player location pin.

signal opened
signal closed

const WorldRegistryScript := preload("res://scripts/world/world_registry.gd")
const MAP_ART_PATH: String = "res://assets/ui/world_map_art.png"
const PLAYER_TEX_PATH: String = "res://assets/characters/player_placeholder.png"

@onready var panel: PanelContainer = $Center/Panel
@onready var current_loc_label: Label = $Center/Panel/Margin/VBox/CurrentLocLabel
@onready var map_canvas: Control = $Center/Panel/Margin/VBox/MapBg/MapCanvas

var _current_scene_path: String = "res://scenes/world/farm_world.tscn"
var _node_badges: Dictionary = {} # location_id -> PanelContainer
var _player_pin: Control
var _pin_base_pos: Vector2 = Vector2.ZERO
var _bob_time: float = 0.0


func _ready() -> void:
	layer = 12
	panel.visible = false
	_build_map_nodes()


func _process(delta: float) -> void:
	if not panel.visible or _player_pin == null:
		return
	_bob_time += delta * 4.5
	_player_pin.position = _pin_base_pos + Vector2(0.0, -absf(sin(_bob_time)) * 3.0)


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
	if ResourceLoader.exists(MAP_ART_PATH):
		var bg := TextureRect.new()
		bg.texture = load(MAP_ART_PATH) as Texture2D
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_SCALE
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_canvas.add_child(bg)

	for loc in WorldRegistryScript.LOCATIONS:
		if loc["id"] in ["cave_entrance", "guild"]:
			continue
		var badge := PanelContainer.new()
		var pos: Vector2 = loc.get("map_pos", Vector2(60, 60))
		badge.position = pos + Vector2(-42.0, 14.0)
		badge.custom_minimum_size = Vector2(84, 16)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var lbl := Label.new()
		lbl.name = "Title"
		lbl.text = loc["name"]
		lbl.add_theme_font_size_override("font_size", 8)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.add_child(lbl)

		map_canvas.add_child(badge)
		_node_badges[loc["id"]] = badge

	_player_pin = _create_player_pin()
	map_canvas.add_child(_player_pin)


func _create_player_pin() -> Control:
	var pin := PanelContainer.new()
	pin.custom_minimum_size = Vector2(20, 20)
	pin.size = Vector2(20, 20)
	pin.z_index = 10
	pin.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.96, 0.82, 1.0)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(0.86, 0.18, 0.14, 1.0)
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_right = 10
	sb.corner_radius_bottom_left = 10
	sb.content_margin_left = 2
	sb.content_margin_top = 2
	sb.content_margin_right = 2
	sb.content_margin_bottom = 2
	pin.add_theme_stylebox_override("panel", sb)

	if ResourceLoader.exists(PLAYER_TEX_PATH):
		var atlas := AtlasTexture.new()
		atlas.atlas = load(PLAYER_TEX_PATH) as Texture2D
		atlas.region = Rect2(16, 4, 32, 32)
		var icon := TextureRect.new()
		icon.texture = atlas
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pin.add_child(icon)

	return pin


func _refresh() -> void:
	var active_loc: Dictionary = WorldRegistryScript.get_location_by_scene(_current_scene_path)
	var active_id: String = str(active_loc.get("id", "farm"))
	var badge_active_id: String = "dungeon" if active_id == "cave_entrance" else ("guild_district" if active_id == "guild" else active_id)
	current_loc_label.text = "Lokasi Saat Ini: %s" % str(active_loc.get("name", "Lahan Pertanian"))

	for loc in WorldRegistryScript.LOCATIONS:
		var id: String = loc["id"]
		if not _node_badges.has(id):
			continue
		var badge: PanelContainer = _node_badges[id]
		var is_active: bool = (id == badge_active_id)

		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.82, 0.24, 0.14, 0.96) if is_active else Color(0.96, 0.89, 0.72, 0.90)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		style.border_color = Color(1.0, 0.86, 0.36, 1.0) if is_active else Color(0.56, 0.38, 0.18, 0.9)
		style.corner_radius_top_left = 3
		style.corner_radius_top_right = 3
		style.corner_radius_bottom_right = 3
		style.corner_radius_bottom_left = 3
		style.content_margin_left = 4
		style.content_margin_right = 4
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		badge.add_theme_stylebox_override("panel", style)

		var title: Label = badge.get_node("Title") as Label
		if title != null:
			title.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88, 1.0) if is_active else Color(0.26, 0.14, 0.05, 1.0))

		if is_active and _player_pin != null:
			var map_pos: Vector2 = loc.get("map_pos", Vector2(60, 60))
			_pin_base_pos = map_pos - Vector2(10.0, 14.0)
			_player_pin.position = _pin_base_pos
