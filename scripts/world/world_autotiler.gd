class_name WorldAutoTiler
extends RefCounted
## Post-processes world TileMapLayers to apply clean meadow grass variations,
## 47-tile blob cream dirt paths (smooth outer & inner corners + isolated patches),
## rocky slate riverbanks with scalloped grass overhangs, earthen cliff terraces
## with wooden stairs, and connected timber fences.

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
const ATLAS_WATER_ROCK := Vector2i(6, 1)
const ATLAS_DIRT_PEBBLE := Vector2i(7, 1)

# Extra grass/flower variants in Row 23
const ATLAS_FLOWER_GOLD := Vector2i(1, 23)
const ATLAS_FLOWER_DAISY := Vector2i(2, 23)

# Rocky slate riverbank cliff tiles (Rows 19-20)
const ATLAS_BANK_N := Vector2i(0, 19)
const ATLAS_BANK_NW_IN := Vector2i(1, 19)
const ATLAS_BANK_NE_IN := Vector2i(2, 19)
const ATLAS_BANK_N_MOSS := Vector2i(3, 19)
const ATLAS_BANK_W := Vector2i(4, 19)
const ATLAS_BANK_E := Vector2i(5, 19)
const ATLAS_BANK_S := Vector2i(6, 19)
const ATLAS_BANK_SW_OUT := Vector2i(7, 19)
const ATLAS_BANK_SE_OUT := Vector2i(0, 20)
const ATLAS_BANK_NW_PEN := Vector2i(1, 20)
const ATLAS_BANK_NE_PEN := Vector2i(2, 20)
const ATLAS_BANK_WS_IN := Vector2i(3, 20)
const ATLAS_BANK_ES_IN := Vector2i(4, 20)
const ATLAS_BANK_N_ALT := Vector2i(6, 20)
const ATLAS_BANK_S_FLOWER := Vector2i(7, 20)

# Earthen land cliff & wooden stair tiles (Rows 21-22)
const ATLAS_CLIFF_S_A := Vector2i(0, 21)
const ATLAS_CLIFF_S_B := Vector2i(1, 21)
const ATLAS_CLIFF_SW := Vector2i(2, 21)
const ATLAS_CLIFF_SE := Vector2i(3, 21)
const ATLAS_CLIFF_W := Vector2i(4, 21)
const ATLAS_CLIFF_E := Vector2i(5, 21)
const ATLAS_CLIFF_N := Vector2i(6, 21)
const ATLAS_CLIFF_NW := Vector2i(7, 21)
const ATLAS_CLIFF_NE := Vector2i(0, 22)
const ATLAS_STAIR_SINGLE := Vector2i(1, 22)
const ATLAS_STAIR_LEFT := Vector2i(2, 22)
const ATLAS_STAIR_RIGHT := Vector2i(3, 22)
const ATLAS_CLIFF_MID := Vector2i(4, 22)
const ATLAS_CLIFF_SW_IN := Vector2i(5, 22)
const ATLAS_CLIFF_SE_IN := Vector2i(6, 22)
const ATLAS_CLIFF_S_TUFT := Vector2i(7, 22)

const CREAM_BLOB_MAP := {
	0: Vector2i(0, 13),
	1: Vector2i(1, 13),
	4: Vector2i(2, 13),
	5: Vector2i(3, 13),
	7: Vector2i(4, 13),
	16: Vector2i(5, 13),
	17: Vector2i(6, 13),
	20: Vector2i(7, 13),
	21: Vector2i(0, 14),
	23: Vector2i(1, 14),
	28: Vector2i(2, 14),
	29: Vector2i(3, 14),
	31: Vector2i(4, 14),
	64: Vector2i(5, 14),
	65: Vector2i(6, 14),
	68: Vector2i(7, 14),
	69: Vector2i(0, 15),
	71: Vector2i(1, 15),
	80: Vector2i(2, 15),
	81: Vector2i(3, 15),
	84: Vector2i(4, 15),
	85: Vector2i(5, 15),
	87: Vector2i(6, 15),
	92: Vector2i(7, 15),
	93: Vector2i(0, 16),
	95: Vector2i(1, 16),
	112: Vector2i(2, 16),
	113: Vector2i(3, 16),
	116: Vector2i(4, 16),
	117: Vector2i(5, 16),
	119: Vector2i(6, 16),
	124: Vector2i(7, 16),
	125: Vector2i(0, 17),
	127: Vector2i(1, 17),
	193: Vector2i(2, 17),
	197: Vector2i(3, 17),
	199: Vector2i(4, 17),
	209: Vector2i(5, 17),
	213: Vector2i(6, 17),
	215: Vector2i(7, 17),
	221: Vector2i(0, 18),
	223: Vector2i(1, 18),
	241: Vector2i(2, 18),
	245: Vector2i(3, 18),
	247: Vector2i(4, 18),
	253: Vector2i(5, 18),
	255: Vector2i(6, 18),
}


static func apply(ground_layer: TileMapLayer, boundary_layer: TileMapLayer) -> void:
	if ground_layer != null:
		_process_ground(ground_layer)
		_process_water(ground_layer, true)
	if boundary_layer != null:
		_process_water(boundary_layer, false)
		_process_fences(boundary_layer)


## Places an elevated earthen cliff terrace on ground_layer with wooden stairs on its south face.
static func place_cliff_terrace(
	layer: TileMapLayer,
	rect: Rect2i,
	stair_xs: Array[int],
	include_top_rim: bool = true,
	include_left_edge: bool = true,
	include_right_edge: bool = true
) -> void:
	if layer == null or rect.size.x < 2 or rect.size.y < 2:
		return
	var x0: int = rect.position.x
	var x1: int = rect.position.x + rect.size.x - 1
	var y0: int = rect.position.y
	var y1: int = rect.position.y + rect.size.y - 1

	var stair_set: Dictionary = {}
	for sx in stair_xs:
		stair_set[sx] = true

	# Top rim (north edge of elevated plateau)
	if include_top_rim:
		for x in range(x0, x1 + 1):
			if x == x0 and include_left_edge:
				layer.set_cell(Vector2i(x, y0), 0, ATLAS_CLIFF_NW)
			elif x == x1 and include_right_edge:
				layer.set_cell(Vector2i(x, y0), 0, ATLAS_CLIFF_NE)
			else:
				layer.set_cell(Vector2i(x, y0), 0, ATLAS_CLIFF_N)

	# Side edges
	var side_start_y: int = y0 + (1 if include_top_rim else 0)
	for y in range(side_start_y, y1):
		if include_left_edge:
			layer.set_cell(Vector2i(x0, y), 0, ATLAS_CLIFF_W)
		if include_right_edge:
			layer.set_cell(Vector2i(x1, y), 0, ATLAS_CLIFF_E)

	# South front earthen cliff + wooden stairs
	for x in range(x0, x1 + 1):
		if x == x0 and include_left_edge and not stair_set.has(x):
			layer.set_cell(Vector2i(x, y1), 0, ATLAS_CLIFF_SW)
		elif x == x1 and include_right_edge and not stair_set.has(x):
			layer.set_cell(Vector2i(x, y1), 0, ATLAS_CLIFF_SE)
		elif stair_set.has(x):
			var has_l: bool = stair_set.has(x - 1)
			var has_r: bool = stair_set.has(x + 1)
			if has_r and not has_l:
				layer.set_cell(Vector2i(x, y1), 0, ATLAS_STAIR_LEFT)
			elif has_l and not has_r:
				layer.set_cell(Vector2i(x, y1), 0, ATLAS_STAIR_RIGHT)
			else:
				layer.set_cell(Vector2i(x, y1), 0, ATLAS_STAIR_SINGLE)
		else:
			var variant := ATLAS_CLIFF_S_B if posmod(x * 7 + y1 * 3, 3) == 0 else ATLAS_CLIFF_S_A
			layer.set_cell(Vector2i(x, y1), 0, variant)


static func _is_dirt_coord(coord: Vector2i) -> bool:
	return (
		coord == ATLAS_DIRT
		or coord == ATLAS_DIRT_PEBBLE
		or coord == Vector2i(0, 23)
		or coord.y == 2
		or coord.y == 3
		or (coord.y >= 13 and coord.y <= 18)
	)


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
		or coord == ATLAS_WATER_ROCK
		or coord == Vector2i(5, 20)
		or coord == Vector2i(3, 23)
		or coord == Vector2i(4, 23)
		or coord == Vector2i(5, 23)
		or coord.y == 4
		or coord.y == 5
	)


static func _is_fence_coord(coord: Vector2i) -> bool:
	return coord == ATLAS_FENCE or coord.y == 6 or coord.y == 7


static func _is_riverbank_coord(coord: Vector2i) -> bool:
	return (coord.y == 19 or coord.y == 20) and coord != Vector2i(5, 20)


static func _is_earthen_cliff_coord(coord: Vector2i) -> bool:
	return coord.y == 21 or coord.y == 22


static func _is_grass_coord(coord: Vector2i) -> bool:
	return (
		coord == ATLAS_GRASS_A
		or coord == ATLAS_FLOWER
		or coord == ATLAS_GRASS_B
		or coord == ATLAS_TALL_GRASS
		or coord == ATLAS_GRASS_D
		or coord == ATLAS_FLOWER_GOLD
		or coord == ATLAS_FLOWER_DAISY
	)


static func autotile_dirt_cells(layer: TileMapLayer) -> void:
	if layer == null:
		return
	var dirt_set: Dictionary = {}
	var cobble_set: Dictionary = {}
	for cell in layer.get_used_cells():
		var coord: Vector2i = layer.get_cell_atlas_coords(cell)
		if _is_dirt_coord(coord):
			dirt_set[cell] = true
		elif _is_cobble_coord(coord):
			cobble_set[cell] = true
	if not dirt_set.is_empty():
		_apply_dirt_blob(layer, dirt_set, cobble_set)


static func _apply_dirt_blob(layer: TileMapLayer, dirt_set: Dictionary, cobble_set: Dictionary) -> void:
	var used_rect: Rect2i = layer.get_used_rect()
	for raw_cell in dirt_set.keys():
		var cell: Vector2i = raw_cell
		var n: Vector2i = cell + Vector2i(0, -1)
		var ne: Vector2i = cell + Vector2i(1, -1)
		var e: Vector2i = cell + Vector2i(1, 0)
		var se: Vector2i = cell + Vector2i(1, 1)
		var s: Vector2i = cell + Vector2i(0, 1)
		var sw: Vector2i = cell + Vector2i(-1, 1)
		var w: Vector2i = cell + Vector2i(-1, 0)
		var nw: Vector2i = cell + Vector2i(-1, -1)

		var has_n: bool = dirt_set.has(n) or cobble_set.has(n) or not used_rect.has_point(n)
		var has_e: bool = dirt_set.has(e) or cobble_set.has(e) or not used_rect.has_point(e)
		var has_s: bool = dirt_set.has(s) or cobble_set.has(s) or not used_rect.has_point(s)
		var has_w: bool = dirt_set.has(w) or cobble_set.has(w) or not used_rect.has_point(w)

		var mask: int = 0
		if has_n:
			mask |= 1
		if has_e:
			mask |= 4
		if has_s:
			mask |= 16
		if has_w:
			mask |= 64
		if has_n and has_e and (dirt_set.has(ne) or cobble_set.has(ne) or not used_rect.has_point(ne)):
			mask |= 2
		if has_s and has_e and (dirt_set.has(se) or cobble_set.has(se) or not used_rect.has_point(se)):
			mask |= 8
		if has_s and has_w and (dirt_set.has(sw) or cobble_set.has(sw) or not used_rect.has_point(sw)):
			mask |= 32
		if has_n and has_w and (dirt_set.has(nw) or cobble_set.has(nw) or not used_rect.has_point(nw)):
			mask |= 128

		if mask == 255 and posmod(cell.x * 13 + cell.y * 23, 19) == 0:
			layer.set_cell(cell, 0, ATLAS_DIRT_PEBBLE)
		else:
			var atlas: Vector2i = CREAM_BLOB_MAP.get(mask, ATLAS_DIRT)
			layer.set_cell(cell, 0, atlas)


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
		elif coord == ATLAS_FLOWER:
			# Vary wildflower styles across the meadow
			var fh: int = posmod(cell.x * 5 + cell.y * 13, 3)
			if fh == 1:
				layer.set_cell(cell, 0, ATLAS_FLOWER_GOLD)
			elif fh == 2:
				layer.set_cell(cell, 0, ATLAS_FLOWER_DAISY)

	# 1. Vary plain grass into calm meadow variants (tufts, tall grass clumps, clover)
	for cell in grass_cells:
		var h: int = posmod(cell.x * 11 + cell.y * 17 + cell.x * cell.y * 3, 18)
		if h == 0 or h == 11:
			layer.set_cell(cell, 0, ATLAS_TALL_GRASS)
		elif h == 2 or h == 7 or h == 14:
			layer.set_cell(cell, 0, ATLAS_GRASS_B)
		elif h == 4:
			layer.set_cell(cell, 0, ATLAS_GRASS_D)

	var used_rect: Rect2i = layer.get_used_rect()

	# 2. Apply 47-tile blob auto-tile transitions to Cream/Dirt paths!
	_apply_dirt_blob(layer, dirt_set, cobble_set)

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

	# 4. Apply 4-bit cardinal auto-tile transitions to stone plazas & Row 12 Cream<->Cobble transitions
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


static func _process_water(layer: TileMapLayer, build_riverbanks: bool) -> void:
	var cells: Array[Vector2i] = layer.get_used_cells()
	var water_set: Dictionary = {}

	for cell in cells:
		var coord: Vector2i = layer.get_cell_atlas_coords(cell)
		if _is_water_coord(coord):
			water_set[cell] = true

	if water_set.is_empty():
		return

	var bank_set: Dictionary = {}
	if build_riverbanks:
		var used_rect: Rect2i = layer.get_used_rect()
		# Check neighbor cells around water to carve rocky slate riverbanks & grass overhangs
		var candidates: Dictionary = {}
		for raw_w in water_set.keys():
			var wcell: Vector2i = raw_w
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dy == 0:
						continue
					var nc := wcell + Vector2i(dx, dy)
					if not water_set.has(nc) and used_rect.has_point(nc):
						candidates[nc] = true

		for raw_c in candidates.keys():
			var c: Vector2i = raw_c
			var cur: Vector2i = layer.get_cell_atlas_coords(c)
			# Never overwrite bridges/paths, cobble, farm soil, or earthen cliffs
			if not _is_grass_coord(cur) and not _is_riverbank_coord(cur):
				continue

			var wn: bool = water_set.has(c + Vector2i(0, -1))
			var we: bool = water_set.has(c + Vector2i(1, 0))
			var ws: bool = water_set.has(c + Vector2i(0, 1))
			var ww: bool = water_set.has(c + Vector2i(-1, 0))

			var bank_atlas := Vector2i(-1, -1)
			if ws and we and not wn and not ww:
				bank_atlas = ATLAS_BANK_NW_PEN
			elif ws and ww and not wn and not we:
				bank_atlas = ATLAS_BANK_NE_PEN
			elif ws and not wn and not we and not ww:
				var h: int = posmod(c.x * 7 + c.y * 11, 5)
				bank_atlas = ATLAS_BANK_N_MOSS if h == 0 else (ATLAS_BANK_N_ALT if h == 3 else ATLAS_BANK_N)
			elif we and not wn and not ws and not ww:
				bank_atlas = ATLAS_BANK_W
			elif ww and not wn and not ws and not we:
				bank_atlas = ATLAS_BANK_E
			elif wn and we and not ws and not ww:
				bank_atlas = ATLAS_BANK_WS_IN
			elif wn and ww and not ws and not we:
				bank_atlas = ATLAS_BANK_ES_IN
			elif wn and not ws and not we and not ww:
				bank_atlas = ATLAS_BANK_S_FLOWER if posmod(c.x * 5 + c.y * 3, 7) == 0 else ATLAS_BANK_S

			if bank_atlas != Vector2i(-1, -1):
				layer.set_cell(c, 0, bank_atlas)
				bank_set[c] = true

	# Style cyan water tiles; edges touching a rocky bank stay pure water so the bank's foam meets water seamlessly!
	var used_rect_w: Rect2i = layer.get_used_rect()
	for raw_cell in water_set.keys():
		var cell: Vector2i = raw_cell
		var n: Vector2i = cell + Vector2i(0, -1)
		var e: Vector2i = cell + Vector2i(1, 0)
		var s: Vector2i = cell + Vector2i(0, 1)
		var w: Vector2i = cell + Vector2i(-1, 0)

		var mask: int = 0
		if water_set.has(n) or bank_set.has(n) or not used_rect_w.has_point(n):
			mask |= 1
		if water_set.has(e) or bank_set.has(e) or not used_rect_w.has_point(e):
			mask |= 2
		if water_set.has(s) or bank_set.has(s) or not used_rect_w.has_point(s):
			mask |= 4
		if water_set.has(w) or bank_set.has(w) or not used_rect_w.has_point(w):
			mask |= 8

		if mask == 15:
			var is_inner: bool = (
				water_set.has(n) and water_set.has(e) and water_set.has(s) and water_set.has(w)
			)
			var h: int = posmod(cell.x * 7 + cell.y * 13, 12)
			if is_inner and h == 0:
				layer.set_cell(cell, 0, ATLAS_WATER_LILY)
			elif is_inner and h == 1:
				layer.set_cell(cell, 0, ATLAS_WATER_FLOWER)
			elif is_inner and h == 6:
				layer.set_cell(cell, 0, ATLAS_WATER_ROCK)
			elif h in [2, 4, 8, 10]:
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
