extends Node2D
## Scenic River & Waterfall area connecting VillageWorld (south) and DungeonWorld (east).

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")
const CaveEntranceScript := preload("res://scripts/world/cave_entrance.gd")
const WATERFALL_TEX_PATH: String = "res://assets/environment/scenic/scenic_waterfall.png"
const WATERFALL_MASK_PATH: String = "res://assets/environment/scenic/scenic_waterfall_mask.png"
const WATERFALL_SHADER_PATH: String = "res://assets/shaders/waterfall_water.gdshader"
const RIVER_SHADER_PATH: String = "res://assets/shaders/river_tilemap_water.gdshader"

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate
@onready var waterfall_sprite: Sprite2D = $Props/WaterfallCliff/Sprite2D

var _mist: CPUParticles2D


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	_clean_bridge_water_edges()
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_extend_river_beyond_border()
	_setup_area_gates()
	_setup_waterfall_shader()
	_setup_river_shader()
	_setup_mist()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


func _setup_area_gates() -> void:
	# Hide ForestBorder's extended east dirt road behind the cave mouth so no road peeks out.
	if ground_layer != null:
		for x in range(32, 37):
			ground_layer.set_cell(Vector2i(x, 4), 0, Vector2i(0, 0))
			ground_layer.set_cell(Vector2i(x, 5), 0, Vector2i(0, 0))
		WorldAutoTiler.autotile_dirt_cells(ground_layer)

	_add_gate("VillageGate", Vector2(256, 330), "res://assets/environment/shared/gates/village_gate_h.png", true, false)
	_add_cave_entrance("DungeonGate", Vector2(524, 62), "res://assets/environment/dungeon/dungeon_cave_east.png", CaveEntranceScript.MouthDirection.EAST_MOUTH)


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


func _setup_waterfall_shader() -> void:
	if waterfall_sprite == null:
		return
	if ResourceLoader.exists(WATERFALL_TEX_PATH):
		waterfall_sprite.texture = load(WATERFALL_TEX_PATH) as Texture2D
		waterfall_sprite.region_enabled = false
		waterfall_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(WATERFALL_SHADER_PATH) and ResourceLoader.exists(WATERFALL_MASK_PATH):
		var mat := ShaderMaterial.new()
		mat.shader = load(WATERFALL_SHADER_PATH) as Shader
		mat.set_shader_parameter("mask_tex", load(WATERFALL_MASK_PATH) as Texture2D)
		waterfall_sprite.material = mat


func _setup_river_shader() -> void:
	if ground_layer == null or not ResourceLoader.exists(RIVER_SHADER_PATH):
		return
	var mat := ShaderMaterial.new()
	mat.shader = load(RIVER_SHADER_PATH) as Shader
	ground_layer.material = mat


func _clean_bridge_water_edges() -> void:
	# Remove grassy shoreline strips that WorldAutoTiler placed beside the walkable bridge deck (x=19 & x=22)
	# so the turquoise river flows seamlessly straight underneath WoodenBridge!
	if ground_layer == null:
		return
	for bx in [19, 22]:
		ground_layer.set_cell(Vector2i(bx, 6), 0, WorldAutoTiler.ATLAS_BANK_N)
		ground_layer.set_cell(Vector2i(bx, 7), 0, WorldAutoTiler.ATLAS_WATER_A)
		ground_layer.set_cell(Vector2i(bx, 8), 0, WorldAutoTiler.ATLAS_WATER_CALM)
		ground_layer.set_cell(Vector2i(bx, 9), 0, WorldAutoTiler.ATLAS_WATER_A)
		ground_layer.set_cell(Vector2i(bx, 10), 0, WorldAutoTiler.ATLAS_BANK_S)


func _setup_mist() -> void:
	_mist = CPUParticles2D.new()
	_mist.position = Vector2(68, 78)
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

	# Flowing river (y=7..9 across full width x=0..31) and wide top-left waterfall lagoon (x=0..11, y=4..9)
	for y in range(7, 10):
		for x in range(0, w):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	for y in range(4, 10):
		for x in range(0, 12):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	# Water behind top-left waterfall cliff up to top edge of map (x=0..8, y=0..3)
	for y in range(0, 4):
		for x in range(0, 9):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))

	# Wooden bridge crossing over river & north rocky bank (x=20..21, y=6..9) -> walkable cream path under bridge sprite
	for y in range(6, 10):
		ground_layer.set_cell(Vector2i(20, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(21, y), 0, Vector2i(2, 0))

	# South road from VillageWorld (x=15..16, y=18..21) meandering organically toward bridge
	for y in range(18, h):
		ground_layer.set_cell(Vector2i(15, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(16, y), 0, Vector2i(2, 0))
	for y in range(15, 18):
		for x in range(14, 17):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))
	# Weave northeast toward bridge with varying width
	for x in range(15, 18):
		ground_layer.set_cell(Vector2i(x, 14), 0, Vector2i(2, 0))
	for x in range(16, 20):
		ground_layer.set_cell(Vector2i(x, 13), 0, Vector2i(2, 0))
	for x in range(17, 22):
		ground_layer.set_cell(Vector2i(x, 12), 0, Vector2i(2, 0))
	for x in range(19, 22):
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(20, 10), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(21, 10), 0, Vector2i(2, 0))

	# Broken / stepping-stone trail west toward ScenicBench & waterfall pool (jalan terputus)
	ground_layer.set_cell(Vector2i(13, 13), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(12, 12), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(11, 12), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(9, 12), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(8, 12), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(7, 13), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(10, 15), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(18, 16), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(23, 12), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(24, 13), 0, Vector2i(2, 0))

	# North bank path from bridge (y=5) meandering east to DungeonWorld (x=20..31, y=4..5)
	ground_layer.set_cell(Vector2i(20, 5), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(21, 5), 0, Vector2i(2, 0))
	for x in range(20, 23):
		ground_layer.set_cell(Vector2i(x, 4), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(22, 5), 0, Vector2i(2, 0))
	for x in range(23, 27):
		ground_layer.set_cell(Vector2i(x, 4), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(25, 5), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(26, 5), 0, Vector2i(2, 0))
	for x in range(28, w):
		ground_layer.set_cell(Vector2i(x, 4), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 5), 0, Vector2i(2, 0))
	# Broken cream stepping patches on north bank & below stairs
	ground_layer.set_cell(Vector2i(18, 4), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(20, 3), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(21, 3), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(3, 3), 0, Vector2i(2, 0))

	# Elevated Earthen Terraces + Wooden Stairs (top-left is now the grand mossy WaterfallCliff!)
	WorldAutoTiler.place_cliff_terrace(ground_layer, Rect2i(17, 0, 10, 3), [20, 21], false, true, true)
	WorldAutoTiler.place_cliff_terrace(ground_layer, Rect2i(23, 16, 7, 4), [26], true, true, true)

	# Perimeter boundaries (leave top-left waterfall cliff x=0..9 y=0, south gate x=15..16 y=21, east gate x=31 y=4..5, and river y=7..9 open)
	for x in range(w):
		if x > 9:
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		if x != 15 and x != 16:
			boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))
	for y in range(1, h - 1):
		if y > 9:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
		if (y != 4 and y != 5) and (y < 7 or y > 9):
			boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))


func _extend_river_beyond_border() -> void:
	for x in [-5, -4, -3, -2, -1, 32, 33, 34, 35, 36]:
		ground_layer.set_cell(Vector2i(x, 6), 0, WorldAutoTiler.ATLAS_BANK_N)
		ground_layer.set_cell(Vector2i(x, 7), 0, WorldAutoTiler.ATLAS_WATER_A)
		ground_layer.set_cell(Vector2i(x, 8), 0, WorldAutoTiler.ATLAS_WATER_CALM)
		ground_layer.set_cell(Vector2i(x, 9), 0, WorldAutoTiler.ATLAS_WATER_A)
		ground_layer.set_cell(Vector2i(x, 10), 0, WorldAutoTiler.ATLAS_BANK_S)


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
