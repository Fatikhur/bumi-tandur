extends Node2D
## Builds the 16x11 Adventurer Guild interior floor, walls, rug, and exit mat.

@onready var floor_layer: TileMapLayer = $FloorLayer
@onready var wall_layer: TileMapLayer = $WallLayer


func _ready() -> void:
	var w: int = 16
	var h: int = 11
	for y in range(h):
		for x in range(w):
			if x == 0 or x == w - 1 or y == 0 or y == h - 1:
				wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0))
			else:
				floor_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	# Guild hall center rug
	for y in range(4, 8):
		for x in range(5, 11):
			floor_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))

	# Exit doormat
	floor_layer.set_cell(Vector2i(7, 9), 0, Vector2i(3, 0))
	floor_layer.set_cell(Vector2i(8, 9), 0, Vector2i(3, 0))
