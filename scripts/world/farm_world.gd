extends Node2D
## Coordinates world-level visual atmosphere and east village gate opening.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")
const VILLAGE_GATE_TEX_PATH: String = "res://assets/environment/shared/gates/village_gate.png"
const FARM_POND_TEX_PATH: String = "res://assets/environment/farm/farm_pond.png"
const FARM_POND_MASK_PATH: String = "res://assets/environment/farm/farm_pond_mask.png"
const FARM_POND_SHADER_PATH: String = "res://assets/shaders/pond_water.gdshader"

@onready var season_modulate: CanvasModulate = $SeasonModulate
@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer


var _petals: CPUParticles2D


func _ready() -> void:
	_sculpt_farm_landscape()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_setup_village_gate_visual()
	_setup_scenic_pond()
	_setup_petals()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(_on_season_changed)
		_apply_season_tint()


func _setup_petals() -> void:
	_petals = CPUParticles2D.new()
	_petals.position = Vector2(336, 224)
	_petals.z_index = 20
	_petals.amount = 32
	_petals.lifetime = 5.5
	_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_petals.emission_rect_extents = Vector2(330, 210)
	_petals.direction = Vector2(1, 0.6)
	_petals.spread = 25.0
	_petals.gravity = Vector2(6, 8)
	_petals.initial_velocity_min = 6.0
	_petals.initial_velocity_max = 14.0
	_petals.scale_amount_min = 1.5
	_petals.scale_amount_max = 2.5
	_petals.color = Color(0.98, 0.74, 0.86, 0.78)
	add_child(_petals)


func _sculpt_farm_landscape() -> void:
	if ground_layer == null:
		return

	# Expand FarmWorld to a spacious 42x28 tile meadow (672x448 px) so Farmhouse,
	# FarmPlot, Cliff Terraces, ScenicPond, and VillageGate all have generous breathing room!
	const MAP_W: int = 42
	const MAP_H: int = 28

	ground_layer.clear()
	for y in range(MAP_H):
		for x in range(MAP_W):
			var is_flower: bool = ((x * 5 + y * 7) % 13 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	if boundary_layer != null:
		boundary_layer.clear()
		for x in range(MAP_W):
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
			boundary_layer.set_cell(Vector2i(x, MAP_H - 1), 0, Vector2i(1, 1))
		for y in range(1, MAP_H - 1):
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
			if y != 13 and y != 14:
				boundary_layer.set_cell(Vector2i(MAP_W - 1, y), 0, Vector2i(1, 1))

	# FarmPlot soil base (Rect2i(13, 8, 8, 5))
	for y in range(8, 13):
		for x in range(13, 21):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 0))

	# Farmhouse porch & front yard path leading south-east toward main farm road
	for y in range(8, 12):
		for x in range(7, 11):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))
	for y in range(12, 15):
		ground_layer.set_cell(Vector2i(8, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(9, y), 0, Vector2i(2, 0))

	# Main organic farm lane running east past FarmPlot toward the East Village Gate (y=13..14)
	for x in range(10, 23):
		ground_layer.set_cell(Vector2i(x, 14), 0, Vector2i(2, 0))
		if x >= 11 and x <= 19:
			ground_layer.set_cell(Vector2i(x, 15), 0, Vector2i(2, 0))
	for x in range(22, 30):
		ground_layer.set_cell(Vector2i(x, 13), 0, Vector2i(2, 0))
		if x <= 27:
			ground_layer.set_cell(Vector2i(x, 14), 0, Vector2i(2, 0))
	# Gentle stepping break before widening into the East Village Gate approach (x=32..41)
	ground_layer.set_cell(Vector2i(31, 14), 0, Vector2i(2, 0))
	for x in range(33, MAP_W):
		ground_layer.set_cell(Vector2i(x, 13), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 14), 0, Vector2i(2, 0))

	# Organic stepping-stone patches leading toward ScenicPond, North Terrace & SW Terrace
	var patches: Array[Vector2i] = [
		Vector2i(23, 16), Vector2i(24, 17), Vector2i(24, 18),
		Vector2i(14, 17), Vector2i(13, 18),
		Vector2i(7, 17), Vector2i(6, 18),
		Vector2i(28, 10), Vector2i(29, 9), Vector2i(29, 8),
		Vector2i(16, 6), Vector2i(17, 6),
	]
	for p in patches:
		ground_layer.set_cell(p, 0, Vector2i(2, 0))

	# Elevated Earthen Cliff Terraces + Wooden Stairs (kontur daratan bertingkat)
	WorldAutoTiler.place_cliff_terrace(ground_layer, Rect2i(25, 3, 11, 3), [29, 30], true, true, true)
	WorldAutoTiler.place_cliff_terrace(ground_layer, Rect2i(3, 19, 8, 4), [6, 7], true, true, true)


func _setup_village_gate_visual() -> void:
	# Extend cobblestone teaser road right through & past the East Village Gate!
	if ground_layer != null:
		for gx in range(41, 46):
			ground_layer.set_cell(Vector2i(gx, 13), 0, Vector2i(3, 1))
			ground_layer.set_cell(Vector2i(gx, 14), 0, Vector2i(3, 1))
		WorldAutoTiler.apply(ground_layer, null)

	if get_node_or_null("VillageGate") != null:
		return
	var gate := AreaGateScript.new()
	gate.name = "VillageGate"
	gate.position = Vector2(652, 224)
	gate.sprite_scale = Vector2(1.0, 1.0)
	if ResourceLoader.exists(VILLAGE_GATE_TEX_PATH):
		gate.gate_texture = load(VILLAGE_GATE_TEX_PATH) as Texture2D
	gate.show_floating_label = false
	gate.destination_title = ""
	gate.destination_subtitle = ""
	add_child(gate)


func _setup_scenic_pond() -> void:
	if get_node_or_null("ScenicPond") != null:
		return
	if not ResourceLoader.exists(FARM_POND_TEX_PATH):
		return

	var pond_body := StaticBody2D.new()
	pond_body.name = "ScenicPond"
	pond_body.position = Vector2(480, 336)
	pond_body.z_index = -5

	var sprite := Sprite2D.new()
	sprite.name = "PondSprite"
	sprite.texture = load(FARM_POND_TEX_PATH) as Texture2D
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(FARM_POND_SHADER_PATH) and ResourceLoader.exists(FARM_POND_MASK_PATH):
		var mat := ShaderMaterial.new()
		mat.shader = load(FARM_POND_SHADER_PATH) as Shader
		mat.set_shader_parameter("mask_tex", load(FARM_POND_MASK_PATH) as Texture2D)
		sprite.material = mat
	pond_body.add_child(sprite)

	# Tight oval CollisionPolygon2D tracing the actual water basin & shoreline boulders (~102x74 px)
	# so Player can NEVER walk or float onto the water, while still triggering FishingSpot from every shore!
	var col_poly := CollisionPolygon2D.new()
	col_poly.polygon = PackedVector2Array([
		Vector2(-46, -16),
		Vector2(-34, -32),
		Vector2(-10, -36),
		Vector2(18, -36),
		Vector2(42, -26),
		Vector2(52, -8),
		Vector2(50, 14),
		Vector2(36, 30),
		Vector2(10, 36),
		Vector2(-18, 36),
		Vector2(-42, 26),
		Vector2(-50, 6),
	])
	pond_body.add_child(col_poly)

	add_child(pond_body)


func _on_season_changed(_season_id: String) -> void:
	_apply_season_tint()


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
	if _petals != null:
		_petals.emitting = (tm.get_current_season_id() == "Spring")
