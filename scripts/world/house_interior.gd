extends Node2D
## Builds the 14x10 interior floor, walls, rug, and doormat tiles on ready.

@onready var floor_layer: TileMapLayer = $FloorLayer
@onready var wall_layer: TileMapLayer = $WallLayer


func _ready() -> void:
	var w: int = 14
	var h: int = 10
	for y in range(h):
		for x in range(w):
			if x == 0 or x == w - 1 or y == 0 or y == h - 1:
				wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0))
			else:
				floor_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	for y in range(4, 7):
		for x in range(5, 9):
			floor_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))

	floor_layer.set_cell(Vector2i(6, 8), 0, Vector2i(3, 0))
	floor_layer.set_cell(Vector2i(7, 8), 0, Vector2i(3, 0))
