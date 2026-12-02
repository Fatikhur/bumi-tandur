extends Node2D
## Stub scenic area (river & waterfall placeholder for Milestone F1; full detail in F3).

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)


func _build_tiles() -> void:
	var w: int = 24
	var h: int = 16
	for y in range(h):
		for x in range(w):
			var is_flower: bool = ((x * 3 + y * 7) % 10 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# South path from VillageWorld (x=11..12, y=9..15) and east path to Cave (x=12..23, y=8..9)
	for y in range(8, h):
		ground_layer.set_cell(Vector2i(11, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(12, y), 0, Vector2i(2, 0))
	for x in range(12, w):
		ground_layer.set_cell(Vector2i(x, 8), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))

	# Placeholder river strip (north-west)
	for y in range(2, 5):
		for x in range(2, 20):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))

	# Boundaries (leave south gate at x=11..12, y=15 and east gate at x=23, y=8..9)
	for x in range(w):
		boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		if x != 11 and x != 12:
			boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))
	for y in range(1, h - 1):
		boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
		if y != 8 and y != 9:
			boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))
