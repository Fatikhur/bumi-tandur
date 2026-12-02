extends Node2D
## Builds the village plaza, roads, and perimeter boundaries, and applies seasonal tint.

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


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

	# Perimeter fence & hedges (leave west gate open at x=0, y=10..11)
	for x in range(width):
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
