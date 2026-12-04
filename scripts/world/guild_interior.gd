extends Node2D
## Builds the grand 28x20 Fantasy Adventurer Guild Hall interior:
## raised command dais, royal crimson nave carpet, marble arcane sanctuary & armory wings,
## stained-glass north walls, warm atmosphere, and floating ambient dust motes.

const MAP_W: int = 28
const MAP_H: int = 20
const TILE_SIZE: int = 16

const TILE_OAK_FLOOR := Vector2i(0, 0)
const TILE_WALL := Vector2i(1, 0)
const TILE_CRIMSON_RUG := Vector2i(2, 0)
const TILE_EXIT_MAT := Vector2i(3, 0)
const TILE_MARBLE_FLOOR := Vector2i(0, 1)
const TILE_STAINED_WALL := Vector2i(1, 1)
const TILE_NAVY_RUG := Vector2i(2, 1)
const TILE_DAIS_FLOOR := Vector2i(3, 1)

@onready var floor_layer: TileMapLayer = $FloorLayer
@onready var wall_layer: TileMapLayer = $WallLayer


func _ready() -> void:
	set_meta("camera_bounds", Rect2i(0, 0, MAP_W * TILE_SIZE, MAP_H * TILE_SIZE))
	_build_architecture()
	_setup_ambient_motes()


func _build_architecture() -> void:
	var window_cols: Array[int] = [3, 6, 10, 17, 21, 24]

	for y in range(MAP_H):
		for x in range(MAP_W):
			var is_outer_wall: bool = (x == 0 or x == MAP_W - 1 or y == 0 or y == MAP_H - 1)
			var is_north_wainscot: bool = (y == 1 and x > 0 and x < MAP_W - 1)
			if is_outer_wall:
				wall_layer.set_cell(Vector2i(x, y), 0, TILE_WALL)
			elif is_north_wainscot:
				var wall_tile: Vector2i = TILE_STAINED_WALL if x in window_cols else TILE_WALL
				wall_layer.set_cell(Vector2i(x, y), 0, wall_tile)
			else:
				floor_layer.set_cell(Vector2i(x, y), 0, TILE_OAK_FLOOR)

	# 1. Arcane Library & Mana Sanctuary (North-West wing)
	_fill_floor(1, 2, 7, 8, TILE_MARBLE_FLOOR)
	_fill_floor(3, 4, 5, 7, TILE_NAVY_RUG)

	# 2. Armory & Tactical War Room (North-East wing)
	_fill_floor(20, 2, 26, 8, TILE_MARBLE_FLOOR)
	_fill_floor(22, 4, 24, 7, TILE_CRIMSON_RUG)

	# 3. Guild Master's Raised Command Dais (North-Center)
	_fill_floor(9, 2, 18, 5, TILE_DAIS_FLOOR)
	_fill_floor(12, 2, 15, 4, TILE_NAVY_RUG)

	# 4. Grand Central Crimson-Gold Carpet Nave
	_fill_floor(12, 6, 15, 17, TILE_CRIMSON_RUG)

	# 5. Cozy Tavern & Hearth Lounge Rug (South-West)
	_fill_floor(3, 13, 8, 16, TILE_CRIMSON_RUG)

	# 6. Adventurer's Rest & Strategy Rug (South-East)
	_fill_floor(19, 13, 24, 16, TILE_NAVY_RUG)

	# 7. Grand Entrance Threshold Mat
	for x in range(12, 16):
		floor_layer.set_cell(Vector2i(x, 18), 0, TILE_EXIT_MAT)


func _fill_floor(x0: int, y0: int, x1: int, y1: int, tile: Vector2i) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			floor_layer.set_cell(Vector2i(x, y), 0, tile)


func _setup_ambient_motes() -> void:
	var motes := CPUParticles2D.new()
	motes.name = "HallDustMotes"
	motes.position = Vector2(float(MAP_W * TILE_SIZE) * 0.5, float(MAP_H * TILE_SIZE) * 0.5)
	motes.z_index = 8
	motes.amount = 24
	motes.lifetime = 5.0
	motes.preprocess = 3.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(200.0, 128.0)
	motes.direction = Vector2(0.2, -1.0)
	motes.spread = 45.0
	motes.gravity = Vector2(0.0, -1.5)
	motes.initial_velocity_min = 2.0
	motes.initial_velocity_max = 6.0
	motes.scale_amount_min = 1.0
	motes.scale_amount_max = 1.6
	motes.color = Color(1.0, 0.92, 0.68, 0.36)
	add_child(motes)
