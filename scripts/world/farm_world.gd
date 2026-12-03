extends Node2D
## Coordinates world-level visual atmosphere and east village gate opening.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")
const VILLAGE_GATE_TEX_PATH: String = "res://assets/environment/village_gate.png"

@onready var season_modulate: CanvasModulate = $SeasonModulate
@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer


var _petals: CPUParticles2D


func _ready() -> void:
	_open_village_gate()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_setup_village_gate_visual()
	_setup_petals()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(_on_season_changed)
		_apply_season_tint()


func _setup_petals() -> void:
	_petals = CPUParticles2D.new()
	_petals.position = Vector2(224, 144)
	_petals.z_index = 20
	_petals.amount = 20
	_petals.lifetime = 5.5
	_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_petals.emission_rect_extents = Vector2(220, 140)
	_petals.direction = Vector2(1, 0.6)
	_petals.spread = 25.0
	_petals.gravity = Vector2(6, 8)
	_petals.initial_velocity_min = 6.0
	_petals.initial_velocity_max = 14.0
	_petals.scale_amount_min = 1.5
	_petals.scale_amount_max = 2.5
	_petals.color = Color(0.98, 0.74, 0.86, 0.78)
	add_child(_petals)


func _open_village_gate() -> void:
	if boundary_layer != null:
		boundary_layer.erase_cell(Vector2i(27, 10))
		boundary_layer.erase_cell(Vector2i(27, 11))
	if ground_layer != null:
		ground_layer.set_cell(Vector2i(26, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(26, 11), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(27, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(27, 11), 0, Vector2i(2, 0))


func _setup_village_gate_visual() -> void:
	# Extend cobblestone teaser road right through & past the East Village Gate!
	if ground_layer != null:
		for gx in range(27, 32):
			ground_layer.set_cell(Vector2i(gx, 10), 0, Vector2i(3, 1))
			ground_layer.set_cell(Vector2i(gx, 11), 0, Vector2i(3, 1))
		WorldAutoTiler.apply(ground_layer, null)

	if get_node_or_null("VillageGate") != null:
		return
	var gate := AreaGateScript.new()
	gate.name = "VillageGate"
	gate.position = Vector2(428, 176)
	gate.sprite_scale = Vector2(1.0, 1.0)
	if ResourceLoader.exists(VILLAGE_GATE_TEX_PATH):
		gate.gate_texture = load(VILLAGE_GATE_TEX_PATH) as Texture2D
	gate.destination_title = "→ Alun-Alun Desa"
	gate.destination_subtitle = "Pasar, Plaza & Warga"
	gate.detect_radius = 96.0
	gate.label_offset = Vector2(-10, -68)
	add_child(gate)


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
