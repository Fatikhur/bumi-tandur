extends Node2D
## Adventurer Guild District & Training Field connecting Plaza (W), Market (S), Cave Entrance (N), and GuildInterior.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")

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
	var w: int = 28
	var h: int = 20

	for y in range(h):
		for x in range(w):
			var is_flower: bool = ((x * 3 + y * 11) % 11 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# West road from Plaza (x=0..15, y=9..10)
	for x in range(0, 16):
		ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))

	# North-South road (Market S <-> Guild <-> Cave Entrance N): x=13..14
	for y in range(0, h):
		ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(14, y), 0, Vector2i(2, 0))

	# Stone Courtyard in front of Guild Hall (x=5..12, y=6..12)
	for y in range(6, 13):
		for x in range(5, 13):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# Training Field dirt arena (x=16..24, y=5..14)
	for y in range(5, 15):
		for x in range(16, 25):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))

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
