extends Node2D
## Adventurer Guild District & Training Field connecting Plaza (W), Market (S), Cave Entrance (N), and GuildInterior.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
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

	# West road from Plaza (x=0..15, varied width y=9..10)
	for x in range(0, 16):
		ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
		if x <= 3 or x >= 12:
			ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(2, 8), 0, Vector2i(2, 0))

	# North-South road (Market S <-> Guild <-> Cave Entrance N): x=13..14 with organic bends
	for y in range(0, h):
		ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
		if y != 3 and y != 16:
			ground_layer.set_cell(Vector2i(14, y), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(12, 2), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(15, 17), 0, Vector2i(2, 0))

	# Stone Courtyard in front of Guild Hall (x=5..12, y=6..12)
	for y in range(6, 13):
		for x in range(5, 13):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# Organic worn Training Field arena (rounded corners + broken side patches)
	for y in range(5, 15):
		for x in range(16, 25):
			if (x == 16 or x == 24) and (y == 5 or y == 14):
				continue
			if x == 24 and (y == 6 or y == 13):
				continue
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))
	for p in [Vector2i(25, 8), Vector2i(25, 11), Vector2i(18, 16), Vector2i(22, 4)]:
		ground_layer.set_cell(p, 0, Vector2i(2, 0))

	# NE Earthen Cliff Overlook + Wooden Stairs
	WorldAutoTiler.place_cliff_terrace(ground_layer, Rect2i(19, 1, 7, 3), [22], true, true, true)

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
