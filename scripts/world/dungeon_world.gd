extends Node2D
## Stub cave/dungeon entrance area (placeholder for Milestone F1; full dungeon in F7).

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)


func _build_tiles() -> void:
	var w: int = 18
	var h: int = 14
	for y in range(h):
		for x in range(w):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	for x in range(w):
		boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(2, 1))
	for y in range(1, h - 1):
		if y != 6 and y != 7:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))
