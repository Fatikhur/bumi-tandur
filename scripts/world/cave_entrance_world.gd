extends Node2D
## Exterior Cave Entrance clearing between ScenicWorld (west) and DungeonWorld (cave mouth).

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate

var _sparks: CPUParticles2D


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	_setup_sparks()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


func _setup_sparks() -> void:
	_sparks = CPUParticles2D.new()
	_sparks.position = Vector2(192, 112)
	_sparks.z_index = 18
	_sparks.amount = 14
	_sparks.lifetime = 2.6
	_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_sparks.emission_rect_extents = Vector2(46, 18)
	_sparks.direction = Vector2(0, -1)
	_sparks.spread = 35.0
	_sparks.gravity = Vector2(0, -6)
	_sparks.initial_velocity_min = 4.0
	_sparks.initial_velocity_max = 10.0
	_sparks.scale_amount_min = 1.2
	_sparks.scale_amount_max = 2.2
	_sparks.color = Color(0.56, 0.90, 1.0, 0.78)
	add_child(_sparks)


func _build_tiles() -> void:
	var w: int = 24
	var h: int = 18

	for y in range(h):
		for x in range(w):
			var is_flower: bool = ((x * 5 + y * 9) % 11 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# West dirt road from ScenicWorld (x=0..12, y=11..12)
	for x in range(0, 13):
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 12), 0, Vector2i(2, 0))

	# North-South dirt path leading from South gate (Guild District) straight into the cave mouth (x=11..12, y=7..17)
	for y in range(7, h):
		ground_layer.set_cell(Vector2i(11, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(12, y), 0, Vector2i(2, 0))

	# Stone threshold right in front of the cave mouth
	ground_layer.set_cell(Vector2i(11, 7), 0, Vector2i(3, 1))
	ground_layer.set_cell(Vector2i(12, 7), 0, Vector2i(3, 1))

	# Perimeter boundaries (leave west gate x=0, y=11..12 and south gate x=11..12, y=17 open)
	for x in range(w):
		boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		if x != 11 and x != 12:
			boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))
	for y in range(1, h - 1):
		if y != 11 and y != 12:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
