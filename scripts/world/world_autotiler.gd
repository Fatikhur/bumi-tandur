class_name WorldAutoTiler
extends RefCounted
## Post-processes world TileMapLayers to apply organic grass variations,
## scalloped dirt-to-grass & farm-soil-to-grass transitions, rounded reflective
## pond shorelines with lilypads, and connected horizontal/vertical/corner fences.

const ATLAS_GRASS_A := Vector2i(0, 0)
const ATLAS_FLOWER := Vector2i(1, 0)
const ATLAS_DIRT := Vector2i(2, 0)
const ATLAS_FARM_SOIL := Vector2i(3, 0)
const ATLAS_GRASS_B := Vector2i(4, 0)
const ATLAS_TALL_GRASS := Vector2i(5, 0)
const ATLAS_GRASS_D := Vector2i(6, 0)
const ATLAS_WATER_LILY := Vector2i(7, 0)
const ATLAS_WATER_A := Vector2i(0, 1)
const ATLAS_FENCE := Vector2i(1, 1)
const ATLAS_COBBLE := Vector2i(3, 1)
const ATLAS_WATER_CALM := Vector2i(4, 1)
const ATLAS_WATER_FLOWER := Vector2i(5, 1)


static func apply(ground_layer: TileMapLayer, boundary_layer: TileMapLayer) -> void:
	if ground_layer != null:
		_process_ground(ground_layer)
		_process_water(ground_layer)
	if boundary_layer != null:
		_process_water(boundary_layer)
		_process_fences(boundary_layer)


static func _is_dirt_coord(coord: Vector2i) -> bool:
	return coord == ATLAS_DIRT or coord.y == 2 or coord.y == 3


static func _is_farm_soil_coord(coord: Vector2i) -> bool:
	return coord == ATLAS_FARM_SOIL or coord.y == 8 or coord.y == 9


static func _is_cobble_coord(coord: Vector2i) -> bool:
	return coord == ATLAS_COBBLE or coord.y == 10 or coord.y == 11 or coord.y == 12


static func _is_water_coord(coord: Vector2i) -> bool:
	return (
		coord == ATLAS_WATER_A
		or coord == ATLAS_WATER_CALM
		or coord == ATLAS_WATER_LILY
		or coord == ATLAS_WATER_FLOWER
		or coord.y == 4
		or coord.y == 5
	)


static func _is_fence_coord(coord: Vector2i) -> bool:
	return coord == ATLAS_FENCE or coord.y == 6 or coord.y == 7


static func _process_ground(layer: TileMapLayer) -> void:
	var cells: Array[Vector2i] = layer.get_used_cells()
	var dirt_set: Dictionary = {}
	var farm_set: Dictionary = {}
	var cobble_set: Dictionary = {}
	var grass_cells: Array[Vector2i] = []

	for cell in cells:
		var coord: Vector2i = layer.get_cell_atlas_coords(cell)
		if _is_dirt_coord(coord):
			dirt_set[cell] = true
		elif _is_farm_soil_coord(coord):
			farm_set[cell] = true
		elif _is_cobble_coord(coord):
			cobble_set[cell] = true
		elif coord == ATLAS_GRASS_A:
			grass_cells.append(cell)

	# 1. Vary plain grass into lush meadow variants (tufts + tall grass clumps)
	for cell in grass_cells:
		var h: int = posmod(cell.x * 11 + cell.y * 17 + cell.x * cell.y * 3, 12)
		if h == 0 or h == 7:
			layer.set_cell(cell, 0, ATLAS_TALL_GRASS)
		elif h == 2 or h == 5 or h == 9:
			layer.set_cell(cell, 0, ATLAS_GRASS_B)
		elif h == 4:
			layer.set_cell(cell, 0, ATLAS_GRASS_D)

	var used_rect: Rect2i = layer.get_used_rect()

	# 2. Apply 4-bit cardinal auto-tile transitions to dirt paths
	# Treat adjacent cobblestone as connected so roads flow cleanly into stone plazas.
	for raw_cell in dirt_set.keys():
		var cell: Vector2i = raw_cell
		var mask: int = 0
		var n: Vector2i = cell + Vector2i(0, -1)
		var e: Vector2i = cell + Vector2i(1, 0)
		var s: Vector2i = cell + Vector2i(0, 1)
		var w: Vector2i = cell + Vector2i(-1, 0)
		if dirt_set.has(n) or cobble_set.has(n) or not used_rect.has_point(n):
			mask |= 1
		if dirt_set.has(e) or cobble_set.has(e) or not used_rect.has_point(e):
			mask |= 2
		if dirt_set.has(s) or cobble_set.has(s) or not used_rect.has_point(s):
			mask |= 4
		if dirt_set.has(w) or cobble_set.has(w) or not used_rect.has_point(w):
			mask |= 8
		var atlas: Vector2i = Vector2i(mask % 8, 2 + (mask >> 3))
		layer.set_cell(cell, 0, atlas)

	# 3. Apply 4-bit cardinal auto-tile transitions to fertile farmable soil area
	for raw_cell in farm_set.keys():
		var cell: Vector2i = raw_cell
		var mask: int = 0
		if farm_set.has(cell + Vector2i(0, -1)):
			mask |= 1
		if farm_set.has(cell + Vector2i(1, 0)):
			mask |= 2
		if farm_set.has(cell + Vector2i(0, 1)):
			mask |= 4
		if farm_set.has(cell + Vector2i(-1, 0)):
			mask |= 8
		var atlas: Vector2i = Vector2i(mask % 8, 8 + (mask >> 3))
		layer.set_cell(cell, 0, atlas)

	# 4. Apply 4-bit cardinal auto-tile transitions to medieval cobblestone plazas
	# Use Row 12 organic Dirt<->Cobblestone transition tiles where cobblestone meets dirt!
	for raw_cell in cobble_set.keys():
		var cell: Vector2i = raw_cell
		var n: Vector2i = cell + Vector2i(0, -1)
		var e: Vector2i = cell + Vector2i(1, 0)
		var s: Vector2i = cell + Vector2i(0, 1)
		var w: Vector2i = cell + Vector2i(-1, 0)
		var n_dirt: bool = dirt_set.has(n)
		var e_dirt: bool = dirt_set.has(e)
		var s_dirt: bool = dirt_set.has(s)
		var w_dirt: bool = dirt_set.has(w)
		var n_grass: bool = used_rect.has_point(n) and not cobble_set.has(n) and not n_dirt
		var s_grass: bool = used_rect.has_point(s) and not cobble_set.has(s) and not s_dirt

		if w_dirt:
			var col: int = 4 if n_grass else (5 if s_grass else 0)
			layer.set_cell(cell, 0, Vector2i(col, 12))
			continue
		if e_dirt:
			var col: int = 6 if n_grass else (7 if s_grass else 1)
			layer.set_cell(cell, 0, Vector2i(col, 12))
			continue
		if n_dirt:
			layer.set_cell(cell, 0, Vector2i(2, 12))
			continue
		if s_dirt:
			layer.set_cell(cell, 0, Vector2i(3, 12))
			continue

		var mask: int = 0
		if cobble_set.has(n) or not used_rect.has_point(n):
			mask |= 1
		if cobble_set.has(e) or not used_rect.has_point(e):
			mask |= 2
		if cobble_set.has(s) or not used_rect.has_point(s):
			mask |= 4
		if cobble_set.has(w) or not used_rect.has_point(w):
			mask |= 8
		var atlas: Vector2i = Vector2i(mask % 8, 10 + (mask >> 3))
		layer.set_cell(cell, 0, atlas)


static func _process_water(layer: TileMapLayer) -> void:
	var cells: Array[Vector2i] = layer.get_used_cells()
	var water_set: Dictionary = {}

	for cell in cells:
		var coord: Vector2i = layer.get_cell_atlas_coords(cell)
		if _is_water_coord(coord):
			water_set[cell] = true

	if water_set.is_empty():
		return

	# Apply rounded reflective shoreline banks & varied pond interiors
	for raw_cell in water_set.keys():
		var cell: Vector2i = raw_cell
		var mask: int = 0
		if water_set.has(cell + Vector2i(0, -1)):
			mask |= 1
		if water_set.has(cell + Vector2i(1, 0)):
			mask |= 2
		if water_set.has(cell + Vector2i(0, 1)):
			mask |= 4
		if water_set.has(cell + Vector2i(-1, 0)):
			mask |= 8

		if mask == 15:
			var h: int = posmod(cell.x * 7 + cell.y * 13, 6)
			if h == 0:
				layer.set_cell(cell, 0, ATLAS_WATER_LILY)
			elif h == 1:
				layer.set_cell(cell, 0, ATLAS_WATER_FLOWER)
			elif h == 2 or h == 4:
				layer.set_cell(cell, 0, ATLAS_WATER_CALM)
			else:
				layer.set_cell(cell, 0, ATLAS_WATER_A)
		else:
			var atlas: Vector2i = Vector2i(mask % 8, 4 + (mask >> 3))
			layer.set_cell(cell, 0, atlas)


static func _process_fences(layer: TileMapLayer) -> void:
	var cells: Array[Vector2i] = layer.get_used_cells()
	var fence_set: Dictionary = {}

	for cell in cells:
		var coord: Vector2i = layer.get_cell_atlas_coords(cell)
		if _is_fence_coord(coord):
			fence_set[cell] = true

	if fence_set.is_empty():
		return

	# Connect horizontal, vertical, corner, and gate-end timber fences
	for raw_cell in fence_set.keys():
		var cell: Vector2i = raw_cell
		var mask: int = 0
		if fence_set.has(cell + Vector2i(0, -1)):
			mask |= 1
		if fence_set.has(cell + Vector2i(1, 0)):
			mask |= 2
		if fence_set.has(cell + Vector2i(0, 1)):
			mask |= 4
		if fence_set.has(cell + Vector2i(-1, 0)):
			mask |= 8
		var atlas: Vector2i = Vector2i(mask % 8, 6 + (mask >> 3))
		layer.set_cell(cell, 0, atlas)
