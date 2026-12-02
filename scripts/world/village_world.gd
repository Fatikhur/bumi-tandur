extends Node2D
## Builds the village plaza, roads, and perimeter boundaries, and applies seasonal tint.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate


var _petals: CPUParticles2D


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	_setup_petals()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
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


func _build_tiles() -> void:
	var width: int = 28
	var height: int = 18

	for y in range(height):
		for x in range(width):
			var is_flower: bool = ((x * 5 + y * 11) % 9 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# West road from FarmWorld
	for x in range(0, 9):
		ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))

	# Central stone plaza
	for y in range(7, 13):
		for x in range(9, 19):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# East village path
	for x in range(19, 25):
		ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))

	# North path to ScenicWorld
	for y in range(0, 7):
		ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(14, y), 0, Vector2i(2, 0))

	# Perimeter fence & hedges (leave west gate x=0, y=10..11 and north gate x=13..14, y=0 open)
	for x in range(width):
		if x != 13 and x != 14:
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, height - 1), 0, Vector2i(1, 1))
	for y in range(1, height - 1):
		if y != 10 and y != 11:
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
		_petals.emitting = (tm.get_current_season_id() == "Spring")
