extends Node2D
## Residential Village area (Perumahan Desa) south of Plaza and west of Market District.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_setup_area_gates()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


func _setup_area_gates() -> void:
	_add_gate("PlazaGate", Vector2(208, 14), "res://assets/environment/shared/gates/village_gate_h.png", true, false)
	_add_gate("MarketGate", Vector2(396, 160), "res://assets/environment/shared/gates/market_gate.png", false, false)


func _add_gate(gate_name: String, pos: Vector2, tex_path: String, horiz: bool, flipped: bool) -> void:
	if get_node_or_null(gate_name) != null:
		return
	var gate := AreaGateScript.new()
	gate.name = gate_name
	gate.position = pos
	gate.is_horizontal = horiz
	gate.flip_h = flipped
	gate.show_floating_label = false
	if ResourceLoader.exists(tex_path):
		gate.gate_texture = load(tex_path) as Texture2D
	add_child(gate)


func _build_tiles() -> void:
	var w: int = 26
	var h: int = 18

	for y in range(h):
		for x in range(w):
			var is_flower: bool = ((x * 7 + y * 5) % 10 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# North path from Plaza (x=12..13, y=0..10) with asymmetric widening
	for y in range(0, 11):
		ground_layer.set_cell(Vector2i(12, y), 0, Vector2i(2, 0))
		if y != 4:
			ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(11, 6), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(11, 7), 0, Vector2i(2, 0))

	# Main residential street going east to Market (x=6..25, varied width y=8..11)
	for x in range(6, w):
		ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
		if x <= 14 or x >= 17:
			ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
	for x in range(14, 18):
		ground_layer.set_cell(Vector2i(x, 8), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(21, 11), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(22, 11), 0, Vector2i(2, 0))

	# House garden paths & broken stepping-stone trails
	for y in range(6, 10):
		ground_layer.set_cell(Vector2i(6, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(7, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(18, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(19, y), 0, Vector2i(2, 0))
	# Broken path toward House 3 & Bench
	ground_layer.set_cell(Vector2i(6, 11), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(7, 11), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(7, 13), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(15, 11), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(16, 12), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(3, 11), 0, Vector2i(2, 0))

	# SW Earthen Terrace + Stairs (clear of Tree_1 and VillagerHouse_3)
	WorldAutoTiler.place_cliff_terrace(ground_layer, Rect2i(1, 12, 4, 4), [2], true, true, true)

	# Perimeter boundaries (leave N gate x=12..13, y=0 and E gate x=25, y=9..10 open)
	for x in range(w):
		if x != 12 and x != 13:
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))
	for y in range(1, h - 1):
		boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(1, 1))
		if y != 9 and y != 10:
			boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
