class_name ForestBorder
extends RefCounted
## Replaces rigid perimeter fences/hedges on outdoor maps with an airy, diverse
## woodland clearing border: wildflowers & ferns along the inner clearing edge,
## mixed sunlit oaks, evergreen pines, and mossy limestone boulders outside the
## playable area — never covering houses, signs, or gameplay components!

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const PROPS_TEX_PATH: String = "res://assets/environment/shared/forest_props.png"
const TREE_TEX_PATH: String = "res://assets/environment/shared/tree_placeholder.png"
const TILE_SIZE: int = 16
const PAD_TILES: int = 5


static func apply(world: Node2D, ground_layer: TileMapLayer, boundary_layer: TileMapLayer) -> void:
	if world == null or ground_layer == null:
		return
	if world.get_node_or_null("ForestBorder") != null:
		return

	var base_rect: Rect2i = ground_layer.get_used_rect()
	if base_rect.size.x <= 0 or base_rect.size.y <= 0:
		return

	var min_x: int = base_rect.position.x
	var max_x: int = base_rect.position.x + base_rect.size.x - 1
	var min_y: int = base_rect.position.y
	var max_y: int = base_rect.position.y + base_rect.size.y - 1

	# 1. Identify perimeter border cells that block movement vs open road gates
	var blocked_perimeter: Dictionary = {}
	var open_gates: Array[Vector2i] = []

	for x in range(min_x, max_x + 1):
		for y in [min_y, max_y]:
			var cell := Vector2i(x, y)
			if _is_perimeter_blocker(boundary_layer, cell):
				blocked_perimeter[cell] = true
			elif _is_walkable_gate(ground_layer, boundary_layer, cell):
				open_gates.append(cell)

	for y in range(min_y + 1, max_y):
		for x in [min_x, max_x]:
			var cell := Vector2i(x, y)
			if _is_perimeter_blocker(boundary_layer, cell):
				blocked_perimeter[cell] = true
			elif _is_walkable_gate(ground_layer, boundary_layer, cell):
				open_gates.append(cell)

	# 2. Erase perimeter fence/bush visuals and replace with clean invisible boundary collision
	var collision_body := StaticBody2D.new()
	collision_body.name = "ForestBorderCollision"
	collision_body.collision_layer = 1
	collision_body.collision_mask = 0
	var box_shape := RectangleShape2D.new()
	box_shape.size = Vector2(TILE_SIZE, TILE_SIZE)

	for raw_cell in blocked_perimeter.keys():
		var cell: Vector2i = raw_cell
		if boundary_layer != null:
			boundary_layer.erase_cell(cell)
		var col := CollisionShape2D.new()
		col.shape = box_shape
		col.position = Vector2(cell.x * TILE_SIZE + TILE_SIZE * 0.5, cell.y * TILE_SIZE + TILE_SIZE * 0.5)
		collision_body.add_child(col)

	world.add_child(collision_body)

	# 3. Extend lush meadow grass AND open gate roads 5 tiles outward on all 4 sides (zero grey void & seamless roads!)
	for y in range(min_y - PAD_TILES, max_y + PAD_TILES + 1):
		for x in range(min_x - PAD_TILES, max_x + PAD_TILES + 1):
			if x >= min_x and x <= max_x and y >= min_y and y <= max_y:
				continue
			var h: int = posmod(x * 11 + y * 17, 12)
			var grass_atlas: Vector2i = Vector2i(1, 0) if h == 0 else (Vector2i(5, 0) if h in [2, 7] else (Vector2i(4, 0) if h < 6 else Vector2i(0, 0)))
			ground_layer.set_cell(Vector2i(x, y), 0, grass_atlas)

	var extended_dirt: bool = false
	for gate in open_gates:
		var gcoord: Vector2i = ground_layer.get_cell_atlas_coords(gate)
		if not WorldAutoTiler._is_dirt_coord(gcoord):
			continue
		extended_dirt = true
		if gate.x == min_x:
			for step in range(1, PAD_TILES + 1):
				ground_layer.set_cell(Vector2i(min_x - step, gate.y), 0, Vector2i(2, 0))
		elif gate.x == max_x:
			for step in range(1, PAD_TILES + 1):
				ground_layer.set_cell(Vector2i(max_x + step, gate.y), 0, Vector2i(2, 0))
		if gate.y == min_y:
			for step in range(1, PAD_TILES + 1):
				ground_layer.set_cell(Vector2i(gate.x, min_y - step), 0, Vector2i(2, 0))
		elif gate.y == max_y:
			for step in range(1, PAD_TILES + 1):
				ground_layer.set_cell(Vector2i(gate.x, max_y + step), 0, Vector2i(2, 0))

	if extended_dirt:
		WorldAutoTiler.autotile_dirt_cells(ground_layer)

	# 4. Load diverse woodland props (0=Sunlit Oak, 1=Pine, 2=Mossy Boulders, 3=Wildflowers)
	var props_tex: Texture2D = load(PROPS_TEX_PATH) as Texture2D
	var oak_dark_tex: Texture2D = load(TREE_TEX_PATH) as Texture2D
	if props_tex == null and oak_dark_tex == null:
		return

	# Low ground layer (wildflowers & mossy rocks along clearing rim — behind Player z=0!)
	var meadow_rim := Node2D.new()
	meadow_rim.name = "ForestMeadowRim"
	meadow_rim.y_sort_enabled = true
	meadow_rim.z_index = -1

	# Outer woodland layer (mixed oaks, pines, & boulders cleanly behind Player z=0!)
	var forest_node := Node2D.new()
	forest_node.name = "ForestBorder"
	forest_node.y_sort_enabled = true
	forest_node.z_index = -1

	# Playable safe zone: keep tall trees OUTSIDE this box so zero components get covered!
	var safe_min_x: float = float(min_x * TILE_SIZE) - 4.0
	var safe_max_x: float = float((max_x + 1) * TILE_SIZE) + 4.0
	var safe_min_y: float = float(min_y * TILE_SIZE) - 2.0
	var safe_max_y: float = float((max_y + 1) * TILE_SIZE) + 12.0

	# A. Scatter airy wildflower & fern patches + occasional small rocks right on the perimeter ring
	if props_tex != null:
		for raw_cell in blocked_perimeter.keys():
			var cell: Vector2i = raw_cell
			var h: int = posmod(cell.x * 29 + cell.y * 43, 100)
			if h < 42:
				var sp := Sprite2D.new()
				sp.texture = props_tex
				sp.region_enabled = true
				# Mostly wildflower clusters (slot 3), occasional mossy boulder (slot 2)
				var slot: int = 2 if (h % 9 == 0) else 3
				sp.region_rect = Rect2(slot * 32, 0, 32, 48)
				sp.offset = Vector2(0, -18)
				sp.position = Vector2(
					cell.x * TILE_SIZE + 8.0 + float((h % 5) - 2),
					cell.y * TILE_SIZE + 10.0 + float(((h / 5) % 5) - 2)
				)
				var sc: float = 0.72 + float(h % 14) * 0.015
				sp.scale = Vector2(sc, sc)
				sp.flip_h = ((h / 7) % 2 == 0)
				meadow_rim.add_child(sp)

	# B. Airy, diverse woodland outside the safe playable rect (oaks + pines + boulders + flowers!)
	var px_min_x: int = (min_x - PAD_TILES) * TILE_SIZE
	var px_max_x: int = (max_x + PAD_TILES + 1) * TILE_SIZE
	var px_min_y: int = (min_y - PAD_TILES) * TILE_SIZE
	var px_max_y: int = (max_y + PAD_TILES + 1) * TILE_SIZE

	var step_x: int = 28
	var step_y: int = 22
	var row_idx: int = 0

	var py: int = px_min_y
	while py <= px_max_y:
		var stagger: int = (step_x / 2) if (row_idx % 2 == 1) else 0
		var px: int = px_min_x + stagger
		while px <= px_max_x:
			var h: int = posmod(px * 31 + py * 47 + row_idx * 17, 1000)
			# Leave natural airy clearings (~18% open grassy pockets!) so it's not a solid wall
			if (h % 11) == 0:
				px += step_x
				continue

			var jx: float = float((h % 9) - 4)
			var jy: float = float(((h / 9) % 7) - 3)
			var pos := Vector2(float(px) + jx, float(py) + jy)

			var inside_safe: bool = (
				pos.x > safe_min_x
				and pos.x < safe_max_x
				and pos.y > safe_min_y
				and pos.y < safe_max_y
			)
			if not inside_safe and not _near_open_gate(pos, open_gates, base_rect):
				var sp := Sprite2D.new()
				var dist_out: float = _distance_outside_rect(pos, safe_min_x, safe_max_x, safe_min_y, safe_max_y)
				var pick: int = h % 10

				if props_tex != null:
					if pick in [0, 1, 2]:
						# Sunlit Oak Tree (slot 0)
						sp.texture = props_tex
						sp.region_enabled = true
						sp.region_rect = Rect2(0, 0, 32, 48)
					elif pick in [3, 4, 5]:
						# Tall Evergreen Pine Tree (slot 1)
						sp.texture = props_tex
						sp.region_enabled = true
						sp.region_rect = Rect2(32, 0, 32, 48)
					elif pick == 6 and dist_out < 52.0:
						# Mossy Limestone Boulders (slot 2) near clearing edge!
						sp.texture = props_tex
						sp.region_enabled = true
						sp.region_rect = Rect2(64, 0, 32, 48)
					elif pick == 7 and dist_out < 44.0:
						# Wildflower & Fern Cluster (slot 3) in sunlit pockets!
						sp.texture = props_tex
						sp.region_enabled = true
						sp.region_rect = Rect2(96, 0, 32, 48)
					else:
						# Classic Deep Oak Tree (adds rich foliage variety!)
						sp.texture = oak_dark_tex if oak_dark_tex != null else props_tex
						if sp.texture == props_tex:
							sp.region_enabled = true
							sp.region_rect = Rect2(0, 0, 32, 48)
				else:
					sp.texture = oak_dark_tex

				sp.offset = Vector2(0, -18)
				sp.position = pos
				var sc: float = 0.88 + float(h % 24) * 0.01
				sp.scale = Vector2(sc, sc)
				sp.flip_h = ((h / 19) % 2 == 0)

				# Gentle woodland depth shading on deeper outer rows
				var shade: float = clampf(1.0 - (dist_out / 130.0) * 0.22, 0.78, 1.0)
				sp.modulate = Color(shade * 0.97, shade, shade * 0.99, 1.0)
				forest_node.add_child(sp)
			px += step_x
		py += step_y
		row_idx += 1

	world.add_child(meadow_rim)
	world.add_child(forest_node)

	# Camera bounds show ~2.5 tiles of airy diverse woodland around playable map, ZERO grey void!
	var cam_margin: int = 40
	world.set_meta("camera_bounds", Rect2i(
		min_x * TILE_SIZE - cam_margin,
		min_y * TILE_SIZE - cam_margin,
		base_rect.size.x * TILE_SIZE + cam_margin * 2,
		base_rect.size.y * TILE_SIZE + cam_margin * 2
	))


static func _is_perimeter_blocker(boundary_layer: TileMapLayer, cell: Vector2i) -> bool:
	if boundary_layer == null:
		return false
	if boundary_layer.get_cell_source_id(cell) == -1:
		return false
	var coord: Vector2i = boundary_layer.get_cell_atlas_coords(cell)
	return coord == Vector2i(1, 1) or coord == Vector2i(2, 1) or coord.y == 6 or coord.y == 7


static func _is_walkable_gate(ground_layer: TileMapLayer, boundary_layer: TileMapLayer, cell: Vector2i) -> bool:
	if boundary_layer != null and boundary_layer.get_cell_source_id(cell) != -1:
		return false
	return ground_layer.get_cell_source_id(cell) != -1


static func _near_open_gate(pos: Vector2, open_gates: Array[Vector2i], base_rect: Rect2i) -> bool:
	var min_x: int = base_rect.position.x
	var max_x: int = base_rect.position.x + base_rect.size.x - 1
	var min_y: int = base_rect.position.y
	var max_y: int = base_rect.position.y + base_rect.size.y - 1
	for gate in open_gates:
		var gx: float = float(gate.x * TILE_SIZE + TILE_SIZE * 0.5)
		var gy: float = float(gate.y * TILE_SIZE + TILE_SIZE * 0.5)
		# Keep immediate gate opening clear
		if absf(pos.x - gx) < 28.0 and absf(pos.y - gy) < 24.0:
			return true
		if gate.x == min_x and pos.x <= gx and absf(pos.y - gy) < 24.0:
			return true
		if gate.x == max_x and pos.x >= gx and absf(pos.y - gy) < 24.0:
			return true
		if gate.y == min_y and pos.y <= gy and absf(pos.x - gx) < 24.0:
			return true
		if gate.y == max_y and pos.y >= gy and absf(pos.x - gx) < 24.0:
			return true
	return false


static func _distance_outside_rect(pos: Vector2, x0: float, x1: float, y0: float, y1: float) -> float:
	var dx: float = maxf(0.0, maxf(x0 - pos.x, pos.x - x1))
	var dy: float = maxf(0.0, maxf(y0 - pos.y, pos.y - y1))
	return sqrt(dx * dx + dy * dy)
