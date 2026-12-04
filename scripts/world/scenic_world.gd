extends Node2D
## Scenic River & Waterfall area connecting VillageWorld (south) and DungeonWorld (east).

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")
const CaveEntranceScript := preload("res://scripts/world/cave_entrance.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate
@onready var waterfall_sprite: Sprite2D = $Props/WaterfallCliff/Sprite2D

var _waterfall_timer: float = 0.0
var _waterfall_frame: int = 0
var _mist: CPUParticles2D


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_setup_area_gates()
	_setup_mist()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


func _setup_area_gates() -> void:
	if ground_layer != null:
		for y in range(22, 26):
			ground_layer.set_cell(Vector2i(15, y), 0, Vector2i(2, 0))
			ground_layer.set_cell(Vector2i(16, y), 0, Vector2i(2, 0))
		WorldAutoTiler.apply(ground_layer, null)

	_add_gate("VillageGate", Vector2(256, 330), "res://assets/environment/village_gate_h.png", true, false)
	_add_cave_entrance("DungeonGate", Vector2(516, 76), "res://assets/environment/dungeon_cave_east.png", CaveEntranceScript.MouthDirection.EAST_MOUTH)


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


func _process(delta: float) -> void:
	if waterfall_sprite == null:
		return
	_waterfall_timer += delta
	if _waterfall_timer >= 0.28:
		_waterfall_timer = 0.0
		_waterfall_frame = 1 - _waterfall_frame
		waterfall_sprite.region_rect = Rect2(_waterfall_frame * 64, 0, 64, 64)


func _setup_mist() -> void:
	_mist = CPUParticles2D.new()
	_mist.position = Vector2(176, 64)
	_mist.z_index = 15
	_mist.amount = 18
	_mist.lifetime = 1.6
	_mist.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_mist.emission_rect_extents = Vector2(24, 6)
	_mist.direction = Vector2(0, -0.4)
	_mist.spread = 55.0
	_mist.gravity = Vector2(0, -8)
	_mist.initial_velocity_min = 6.0
	_mist.initial_velocity_max = 14.0
	_mist.scale_amount_min = 1.5
	_mist.scale_amount_max = 3.0
	_mist.color = Color(0.86, 0.96, 1.0, 0.65)
	add_child(_mist)


func _build_tiles() -> void:
	var w: int = 32
	var h: int = 22

	for y in range(h):
		for x in range(w):
			var is_flower: bool = ((x * 3 + y * 7) % 10 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# Flowing river (y=7..9 across full width x=0..31) and wider waterfall pool (x=6..15, y=4..9)
	for y in range(7, 10):
		for x in range(0, w):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	for y in range(4, 10):
		for x in range(6, 16):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	# Water behind waterfall up to top edge of map (x=9..12, y=0..3)
	for y in range(0, 4):
		for x in range(9, 13):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))

	# Wooden bridge crossing over river (x=20..21, y=7..9) -> walkable dirt under bridge sprite
	for y in range(7, 10):
		ground_layer.set_cell(Vector2i(20, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(21, y), 0, Vector2i(2, 0))

	# South road from VillageWorld (x=15..16, y=11..21)
	for y in range(11, h):
		ground_layer.set_cell(Vector2i(15, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(16, y), 0, Vector2i(2, 0))

	# Riverside path to waterfall fishing spot & bridge
	for x in range(9, 23):
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 12), 0, Vector2i(2, 0))
	for y in range(10, 12):
		ground_layer.set_cell(Vector2i(20, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(21, y), 0, Vector2i(2, 0))

	# North bank path from bridge east to DungeonWorld (x=20..31, y=5..6)
	for x in range(20, w):
		ground_layer.set_cell(Vector2i(x, 5), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 6), 0, Vector2i(2, 0))

	# Perimeter boundaries (leave waterfall top x=9..12 y=0, south gate x=15..16 y=21, east gate x=31 y=5..6, and river y=7..9 open)
	for x in range(w):
		if x < 9 or x > 12:
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		if x != 15 and x != 16:
			boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))
	for y in range(1, h - 1):
		if y < 7 or y > 9:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
		if (y != 5 and y != 6) and (y < 7 or y > 9):
			boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
