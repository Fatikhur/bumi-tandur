extends Node2D
## Builds the expanded Village Plaza, Market District, roads, and perimeter boundaries.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate


var _petals: CPUParticles2D


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_setup_petals()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


func _setup_petals() -> void:
	_petals = CPUParticles2D.new()
	_petals.position = Vector2(304, 192)
	_petals.z_index = 20
	_petals.amount = 28
	_petals.lifetime = 5.5
	_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_petals.emission_rect_extents = Vector2(300, 190)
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
	var width: int = 38
	var height: int = 24

	for y in range(height):
		for x in range(width):
			var is_flower: bool = ((x * 5 + y * 11) % 9 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# West road from FarmWorld
	for x in range(0, 12):
		ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))

	# Central Village Plaza (stone)
	for y in range(8, 14):
		for x in range(12, 24):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# North path to ScenicWorld
	for y in range(0, 8):
		ground_layer.set_cell(Vector2i(17, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(18, y), 0, Vector2i(2, 0))

	# House & Guild paths
	for y in range(5, 10):
		ground_layer.set_cell(Vector2i(8, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(9, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(24, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(25, y), 0, Vector2i(2, 0))

	# East path toward Guild Hall area
	for x in range(24, 34):
		ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))
	for y in range(8, 10):
		ground_layer.set_cell(Vector2i(32, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(33, y), 0, Vector2i(2, 0))

	# Avenue from Village Plaza to Market District
	for y in range(14, 16):
		ground_layer.set_cell(Vector2i(17, y), 0, Vector2i(3, 1))
		ground_layer.set_cell(Vector2i(18, y), 0, Vector2i(3, 1))

	# Market District stone promenade
	for y in range(16, 19):
		for x in range(8, 30):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# Dirt pads under market stalls
	for y in range(19, 21):
		for x in range(9, 29):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))

	# Perimeter fence & hedges (leave west gate x=0, y=10..11 and north gate x=17..18, y=0 open)
	for x in range(width):
		if x != 17 and x != 18:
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
