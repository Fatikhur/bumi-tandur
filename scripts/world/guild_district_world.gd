extends Node2D
## Adventurer Guild District & Training Field connecting Plaza (W), Market (S), Cave Entrance (N), and GuildInterior.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")
const CaveEntranceScript := preload("res://scripts/world/cave_entrance.gd")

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
	_add_gate("PlazaGate", Vector2(20, 160), "res://assets/environment/shared/gates/village_gate.png", false, true)
	_add_gate("MarketGate", Vector2(224, 298), "res://assets/environment/shared/gates/market_gate_h.png", true, false)
	_add_cave_entrance("DungeonGate", Vector2(224, 4), "res://assets/environment/dungeon/dungeon_cave_north.png", CaveEntranceScript.MouthDirection.NORTH_MOUTH)


func _add_cave_entrance(cave_name: String, pos: Vector2, tex_path: String, dir: CaveEntranceScript.MouthDirection) -> void:
	if get_node_or_null(cave_name) != null:
		return
	var cave: CaveEntranceScript = CaveEntranceScript.new()
	cave.name = cave_name
	cave.position = pos
	cave.mouth_direction = dir
	if ResourceLoader.exists(tex_path):
		cave.cave_texture = load(tex_path) as Texture2D
	add_child(cave)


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
	var w: int = 28
	var h: int = 20

	for y in range(h):
		for x in range(w):
			var is_flower: bool = ((x * 3 + y * 11) % 11 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# West road from Plaza (x=0..15, varied width y=9..10)
	for x in range(0, 16):
		ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
		if x <= 3 or x >= 12:
			ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(2, 8), 0, Vector2i(2, 0))

	# North-South road (Market S <-> Guild <-> Cave Entrance N): x=13..14 with organic bends
	for y in range(0, h):
		ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
		if y != 3 and y != 16:
			ground_layer.set_cell(Vector2i(14, y), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(12, 2), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(15, 17), 0, Vector2i(2, 0))

	# Grand Stone Courtyard around the Fantasy Guild Hall (x=2..12, y=3..12)
	for y in range(3, 13):
		for x in range(2, 13):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# Organic worn Training Field arena (rounded corners + broken side patches)
	for y in range(5, 15):
		for x in range(16, 25):
			if (x == 16 or x == 24) and (y == 5 or y == 14):
				continue
			if x == 24 and (y == 6 or y == 13):
				continue
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))
	for p in [Vector2i(25, 8), Vector2i(25, 11), Vector2i(18, 16), Vector2i(22, 4)]:
		ground_layer.set_cell(p, 0, Vector2i(2, 0))

	# NE Earthen Cliff Overlook + Wooden Stairs
	WorldAutoTiler.place_cliff_terrace(ground_layer, Rect2i(19, 1, 7, 3), [22], true, true, true)

	# Perimeter boundaries (leave W y=9..10, N x=13..14, S x=13..14 open)
	for x in range(w):
		if x != 13 and x != 14:
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
			boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))
	for y in range(1, h - 1):
		if y != 9 and y != 10:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(1, 1))
		boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
