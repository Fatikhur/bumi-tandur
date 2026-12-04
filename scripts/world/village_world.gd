extends Node2D
## Dedicated Village Plaza (Alun-Alun Desa) connecting Farm (W), Scenic (N), Residential (S), and Guild District (E).

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")
const FOUNTAIN_TEX_PATH: String = "res://assets/environment/village/plaza_fountain.png"
const FOUNTAIN_MASK_PATH: String = "res://assets/environment/village/plaza_fountain_mask.png"
const FOUNTAIN_SHADER_PATH: String = "res://assets/shaders/fountain_water.gdshader"

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate

var _petals: CPUParticles2D


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_setup_area_gates()
	_setup_fountain_shader()
	_setup_petals()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


func _setup_area_gates() -> void:
	# Extend teaser roads through the ForestBorder on all 4 cardinal exits
	if ground_layer != null:
		for x in range(-4, 0):
			ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
			ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
		for x in range(26, 30):
			ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
			ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
		for y in range(-4, 0):
			ground_layer.set_cell(Vector2i(12, y), 0, Vector2i(2, 0))
			ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
		for y in range(20, 24):
			ground_layer.set_cell(Vector2i(12, y), 0, Vector2i(2, 0))
			ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
		WorldAutoTiler.apply(ground_layer, null)

	_add_gate("FarmGate", Vector2(20, 160), "res://assets/environment/shared/gates/farm_gate.png", false, true)
	_add_gate("GuildGate", Vector2(396, 160), "res://assets/environment/shared/gates/guild_gate.png", false, false)
	_add_gate("ScenicGate", Vector2(208, 14), "res://assets/environment/shared/gates/scenic_gate_h.png", true, false)
	_add_gate("ResidentialGate", Vector2(208, 298), "res://assets/environment/shared/gates/residential_gate_h.png", true, false)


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


func _setup_fountain_shader() -> void:
	var fountain_sprite := get_node_or_null("BuildingsAndProps/PlazaFountain/Sprite2D") as Sprite2D
	if fountain_sprite == null:
		return
	if ResourceLoader.exists(FOUNTAIN_TEX_PATH):
		fountain_sprite.texture = load(FOUNTAIN_TEX_PATH) as Texture2D
		fountain_sprite.region_enabled = false
		fountain_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(FOUNTAIN_SHADER_PATH) and ResourceLoader.exists(FOUNTAIN_MASK_PATH):
		var mat := ShaderMaterial.new()
		mat.shader = load(FOUNTAIN_SHADER_PATH) as Shader
		mat.set_shader_parameter("mask_tex", load(FOUNTAIN_MASK_PATH) as Texture2D)
		fountain_sprite.material = mat


func _setup_petals() -> void:
	_petals = CPUParticles2D.new()
	_petals.position = Vector2(208, 160)
	_petals.z_index = 20
	_petals.amount = 22
	_petals.lifetime = 5.5
	_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_petals.emission_rect_extents = Vector2(200, 150)
	_petals.direction = Vector2(1, 0.6)
	_petals.spread = 25.0
	_petals.gravity = Vector2(6, 8)
	_petals.initial_velocity_min = 6.0
	_petals.initial_velocity_max = 14.0
	_petals.scale_amount_min = 1.5
	_petals.scale_amount_max = 2.5
	_petals.color = Color(0.98, 0.74, 0.86, 0.78)
	add_child(_petals)


func _build_tiles() -> void:
	var width: int = 26
	var height: int = 20

	for y in range(height):
		for x in range(width):
			var is_flower: bool = ((x * 5 + y * 11) % 9 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# West road (Farm) & East road (Guild District): varied width & organic broken patches
	for x in range(0, width):
		ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
		if x <= 4 or x >= 21 or (x >= 7 and x <= 18):
			ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(2, 8), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(3, 8), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(22, 11), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(23, 11), 0, Vector2i(2, 0))

	# North road (Scenic) & South road (Residential Village): x=12..13 with subtle width variance
	for y in range(0, height):
		ground_layer.set_cell(Vector2i(12, y), 0, Vector2i(2, 0))
		if y != 3 and y != 16:
			ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(11, 2), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(14, 17), 0, Vector2i(2, 0))

	# Scattered broken cream stepping patches in corner meadows
	for p in [
		Vector2i(4, 3), Vector2i(5, 4),
		Vector2i(21, 3), Vector2i(20, 4),
		Vector2i(4, 16), Vector2i(6, 15),
		Vector2i(21, 16), Vector2i(19, 15),
	]:
		ground_layer.set_cell(p, 0, Vector2i(2, 0))

	# Circular Stone Plaza centered around the fountain (12.5, 9.5), radius ~5.8 tiles
	var cx: float = 12.5
	var cy: float = 9.5
	for y in range(2, height - 2):
		for x in range(4, width - 4):
			var dx: float = float(x) - cx
			var dy: float = float(y) - cy
			var dist_sq: float = dx * dx + dy * dy
			if dist_sq <= 33.5:
				ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))
			elif dist_sq <= 66.0 and x != 12 and x != 13 and y != 9 and y != 10:
				if (x * 7 + y * 13) % 3 == 0:
					ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0))

	# Perimeter boundaries with 4 directional gates open (W: y=9..10, E: y=9..10, N: x=12..13, S: x=12..13)
	for x in range(width):
		if x != 12 and x != 13:
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
			boundary_layer.set_cell(Vector2i(x, height - 1), 0, Vector2i(1, 1))
	for y in range(1, height - 1):
		if y != 9 and y != 10:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(1, 1))
			boundary_layer.set_cell(Vector2i(width - 1, y), 0, Vector2i(2, 1))


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
	if _petals != null:
		var season_id: String = tm.get_current_season_id()
		_petals.emitting = true
		if season_id == "Spring":
			_petals.color = Color(0.98, 0.74, 0.86, 0.82)
		elif season_id == "Autumn":
			_petals.color = Color(0.95, 0.64, 0.34, 0.78)
		elif season_id == "Winter":
			_petals.color = Color(0.92, 0.96, 1.0, 0.80)
		else:
			_petals.color = Color(1.0, 0.96, 0.76, 0.65)
