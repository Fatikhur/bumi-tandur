class_name MinimapUI
extends CanvasLayer
## Top-right circular real-time minimap displaying terrain, buildings, props, and character face icons.

const TILE_SIZE: int = 16
const SUB: int = 4 # Pixels per tile on the minimap terrain image
const PLAYER_TEX_PATH: String = "res://assets/characters/player_placeholder.png"
const NPC_TEX_PATH: String = "res://assets/characters/npcs_placeholder.png"

@onready var map_frame: Control = $TopRight/CircleClip
@onready var terrain_rect: TextureRect = $TopRight/CircleClip/TerrainTex
@onready var markers_layer: Control = $TopRight/CircleClip/Markers

var _player: Node2D = null
var _world_rect_px: Rect2 = Rect2(0, 0, 448, 288)
var _player_dot: Control
var _npc_dots: Array[Dictionary] = []


func _ready() -> void:
	layer = 4
	_create_player_dot()


func _create_face_marker(tex: Texture2D, region_rect: Rect2, border_col: Color, marker_size: int) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(marker_size, marker_size)
	frame.size = Vector2(marker_size, marker_size)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.92, 0.78, 0.95)
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = border_col
	var rad: int = int(marker_size / 2.0)
	sb.corner_radius_top_left = rad
	sb.corner_radius_top_right = rad
	sb.corner_radius_bottom_right = rad
	sb.corner_radius_bottom_left = rad
	sb.content_margin_left = 1
	sb.content_margin_top = 1
	sb.content_margin_right = 1
	sb.content_margin_bottom = 1
	frame.add_theme_stylebox_override("panel", sb)

	if tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = region_rect
		var icon := TextureRect.new()
		icon.texture = atlas
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(icon)

	return frame


func _create_player_dot() -> void:
	var tex: Texture2D = load(PLAYER_TEX_PATH) as Texture2D if ResourceLoader.exists(PLAYER_TEX_PATH) else null
	_player_dot = _create_face_marker(tex, Rect2(16, 4, 32, 32), Color(0.95, 0.2, 0.16, 1.0), 13)
	_player_dot.z_index = 10
	markers_layer.add_child(_player_dot)


func bind_world(world_node: Node, player_node: Node2D, scene_path: String) -> void:
	_player = player_node
	_build_terrain_texture(world_node, scene_path)
	_rebuild_npc_dots(world_node)
	_update_markers()


func _process(_delta: float) -> void:
	_update_markers()


func _update_markers() -> void:
	var frame_size: Vector2 = map_frame.size
	if frame_size.x <= 0.0 or frame_size.y <= 0.0:
		frame_size = Vector2(72, 72)

	if is_instance_valid(_player):
		_player_dot.visible = true
		var half: Vector2 = _player_dot.size * 0.5
		_player_dot.position = _world_to_minimap(_player.global_position, frame_size) - half
	else:
		_player_dot.visible = false

	for entry in _npc_dots:
		var npc: Node2D = entry["node"] as Node2D
		var dot: Control = entry["dot"] as Control
		if is_instance_valid(npc) and is_instance_valid(dot):
			dot.visible = true
			var half: Vector2 = dot.size * 0.5
			dot.position = _world_to_minimap(npc.global_position, frame_size) - half
		elif is_instance_valid(dot):
			dot.visible = false


func _world_to_minimap(world_pos: Vector2, frame_size: Vector2) -> Vector2:
	var nx: float = clampf((world_pos.x - _world_rect_px.position.x) / maxf(1.0, _world_rect_px.size.x), 0.0, 1.0)
	var ny: float = clampf((world_pos.y - _world_rect_px.position.y) / maxf(1.0, _world_rect_px.size.y), 0.0, 1.0)
	return Vector2(nx * frame_size.x, ny * frame_size.y)


func _rebuild_npc_dots(world_node: Node) -> void:
	for entry in _npc_dots:
		var d: Control = entry["dot"] as Control
		if is_instance_valid(d):
			d.queue_free()
	_npc_dots.clear()

	if world_node == null:
		return
	var npc_tex: Texture2D = load(NPC_TEX_PATH) as Texture2D if ResourceLoader.exists(NPC_TEX_PATH) else null
	var npcs: Array[Node] = []
	_collect_npcs(world_node, npcs)
	for npc in npcs:
		if npc is Node2D:
			var row: int = 0
			if "npc_data" in npc and npc.npc_data != null and "sprite_row" in npc.npc_data:
				row = int(npc.npc_data.sprite_row)
			var face_rect := Rect2(16, row * 256 + 4, 32, 32)
			var dot := _create_face_marker(npc_tex, face_rect, Color(0.2, 0.56, 0.96, 1.0), 11)
			dot.z_index = 8
			markers_layer.add_child(dot)
			_npc_dots.append({"node": npc, "dot": dot})


func _collect_npcs(node: Node, out: Array[Node]) -> void:
	if node.is_in_group("npc"):
		out.append(node)
	for child in node.get_children():
		_collect_npcs(child, out)


func _build_terrain_texture(world_node: Node, scene_path: String) -> void:
	if world_node == null:
		return
	var base_layer: TileMapLayer = world_node.get_node_or_null("GroundLayer") as TileMapLayer
	if base_layer == null:
		base_layer = world_node.get_node_or_null("FloorLayer") as TileMapLayer
	var wall_layer: TileMapLayer = world_node.get_node_or_null("BoundaryLayer") as TileMapLayer
	if wall_layer == null:
		wall_layer = world_node.get_node_or_null("WallLayer") as TileMapLayer

	if base_layer == null:
		_world_rect_px = Rect2(0, 0, 448, 288)
		terrain_rect.texture = null
		return

	var used: Rect2i = base_layer.get_used_rect()
	if wall_layer != null:
		used = used.merge(wall_layer.get_used_rect())
	if used.size.x <= 0 or used.size.y <= 0:
		used = Rect2i(0, 0, 28, 18)

	_world_rect_px = Rect2(
		Vector2(used.position) * float(TILE_SIZE),
		Vector2(used.size) * float(TILE_SIZE)
	)

	var is_interior: bool = ("interior" in scene_path)
	var img_w: int = used.size.x * SUB
	var img_h: int = used.size.y * SUB
	var img := Image.create(img_w, img_h, false, Image.FORMAT_RGBA8)

	for ty in range(used.size.y):
		for tx in range(used.size.x):
			var cell := Vector2i(used.position.x + tx, used.position.y + ty)
			var col := Color(0.28, 0.56, 0.24, 1.0)
			var base_atlas: Vector2i = base_layer.get_cell_atlas_coords(cell)
			var is_wall: bool = (wall_layer != null and wall_layer.get_cell_source_id(cell) != -1)

			if is_interior:
				if is_wall:
					col = Color(0.32, 0.22, 0.14, 1.0)
				elif base_atlas == Vector2i(2, 0):
					col = Color(0.72, 0.24, 0.24, 1.0)
				elif base_atlas == Vector2i(2, 1):
					col = Color(0.20, 0.34, 0.62, 1.0)
				elif base_atlas == Vector2i(0, 1):
					col = Color(0.56, 0.58, 0.66, 1.0)
				elif base_atlas == Vector2i(3, 1):
					col = Color(0.74, 0.54, 0.32, 1.0)
				elif base_atlas == Vector2i(0, 0) or base_atlas == Vector2i(3, 0):
					col = Color(0.66, 0.48, 0.3, 1.0)
			else:
				col = Color(0.28, 0.56, 0.24, 1.0)
				if base_atlas in [Vector2i(0, 1), Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1), Vector2i(7, 0), Vector2i(5, 20), Vector2i(3, 23), Vector2i(4, 23), Vector2i(5, 23)] or base_atlas.y in [4, 5]:
					col = Color(0.24, 0.56, 0.82, 1.0)
				elif base_atlas in [Vector2i(2, 0), Vector2i(7, 1), Vector2i(0, 23)] or base_atlas.y in [2, 3] or (base_atlas.y >= 13 and base_atlas.y <= 18):
					col = Color(0.54, 0.42, 0.31, 1.0)
				elif base_atlas == Vector2i(3, 0) or base_atlas.y in [8, 9]:
					col = Color(0.45, 0.32, 0.22, 1.0)
				elif base_atlas == Vector2i(3, 1) or base_atlas.y in [10, 11, 12]:
					col = Color(0.58, 0.56, 0.54, 1.0)
				elif base_atlas.y == 19 or base_atlas.y == 20:
					col = Color(0.32, 0.36, 0.40, 1.0)
				elif base_atlas in [Vector2i(1, 22), Vector2i(2, 22), Vector2i(3, 22)]:
					col = Color(0.65, 0.45, 0.25, 1.0)
				elif base_atlas.y == 21 or base_atlas.y == 22:
					col = Color(0.41, 0.30, 0.20, 1.0)
				elif base_atlas in [Vector2i(1, 0), Vector2i(1, 23), Vector2i(2, 23)]:
					col = Color(0.32, 0.62, 0.26, 1.0)
				if is_wall:
					col = Color(0.22, 0.28, 0.22, 1.0) if ("dungeon" in scene_path) else Color(0.20, 0.36, 0.16, 1.0)

			_fill_rect(img, tx * SUB, ty * SUB, SUB, SUB, col)

	_draw_world_props(world_node, img, used)
	terrain_rect.texture = ImageTexture.create_from_image(img)


func _draw_world_props(node: Node, img: Image, used: Rect2i) -> void:
	for child in node.get_children():
		if child.is_in_group("npc") or child.is_in_group("monster"):
			continue
		if child is Node2D:
			var n_name: String = child.name.to_lower()
			var pos: Vector2 = (child as Node2D).position
			var gx: int = int(round((pos.x / float(TILE_SIZE) - float(used.position.x)) * float(SUB)))
			var gy: int = int(round((pos.y / float(TILE_SIZE) - float(used.position.y)) * float(SUB)))

			if "guildhall" in n_name:
				_fill_rect(img, gx - 12, gy - 14, 24, 8, Color(0.22, 0.36, 0.68, 1.0)) # grand royal-blue roof
				_fill_rect(img, gx - 10, gy - 12, 20, 2, Color(0.94, 0.76, 0.24, 1.0)) # gold ridge trim
				_fill_rect(img, gx - 12, gy - 6, 24, 6, Color(0.76, 0.78, 0.84, 1.0)) # stone hall wall
			elif "house" in n_name or n_name == "farmhouse":
				_fill_rect(img, gx - 6, gy - 8, 12, 5, Color(0.82, 0.28, 0.20, 1.0)) # roof
				_fill_rect(img, gx - 6, gy - 3, 12, 4, Color(0.92, 0.84, 0.68, 1.0)) # wall
			elif "stall" in n_name:
				var awning_col := Color(0.28, 0.64, 0.34, 1.0) if "seed" in n_name else (Color(0.76, 0.32, 0.24, 1.0) if "general" in n_name else Color(0.34, 0.36, 0.42, 1.0))
				_fill_rect(img, gx - 6, gy - 5, 12, 4, awning_col)
				_fill_rect(img, gx - 5, gy - 1, 10, 2, Color(0.58, 0.38, 0.22, 1.0))
			elif "tree" in n_name:
				_fill_rect(img, gx - 3, gy - 6, 6, 5, Color(0.14, 0.42, 0.16, 1.0))
				_fill_rect(img, gx - 2, gy - 5, 4, 3, Color(0.22, 0.56, 0.24, 1.0))
			elif "fountain" in n_name:
				_fill_rect(img, gx - 5, gy - 4, 10, 6, Color(0.64, 0.66, 0.7, 1.0))
				_fill_rect(img, gx - 3, gy - 3, 6, 4, Color(0.32, 0.72, 0.94, 1.0))
			elif "bridge" in n_name:
				_fill_rect(img, gx - 4, gy - 6, 8, 12, Color(0.66, 0.44, 0.24, 1.0))
			elif "waterfall" in n_name:
				_fill_rect(img, gx - 8, gy - 6, 16, 10, Color(0.38, 0.40, 0.44, 1.0))
				_fill_rect(img, gx - 4, gy - 6, 8, 10, Color(0.34, 0.74, 0.96, 1.0))
			elif "chest" in n_name or "storage" in n_name:
				_fill_rect(img, gx - 2, gy - 2, 5, 4, Color(0.92, 0.72, 0.20, 1.0))
			elif "crystal" in n_name:
				_fill_rect(img, gx - 2, gy - 3, 4, 4, Color(0.36, 0.84, 0.98, 1.0))
			elif "torch" in n_name or "lantern" in n_name:
				_fill_rect(img, gx - 1, gy - 2, 2, 3, Color(0.98, 0.74, 0.24, 1.0))
			elif "rock" in n_name or "stalagmite" in n_name:
				_fill_rect(img, gx - 3, gy - 3, 6, 4, Color(0.46, 0.48, 0.54, 1.0))
			elif "sign" in n_name or "board" in n_name or "bench" in n_name or "bed" in n_name or "desk" in n_name:
				_fill_rect(img, gx - 2, gy - 2, 4, 3, Color(0.64, 0.44, 0.24, 1.0))

		if child.get_child_count() > 0:
			var cname: String = child.name.to_lower()
			if cname in ["buildingsandprops", "props", "furniture", "buildings", "trees"]:
				_draw_world_props(child, img, used)


func _fill_rect(img: Image, x0: int, y0: int, w: int, h: int, col: Color) -> void:
	var max_w: int = img.get_width()
	var max_h: int = img.get_height()
	for yy in range(maxi(0, y0), mini(max_h, y0 + h)):
		for xx in range(maxi(0, x0), mini(max_w, x0 + w)):
			img.set_pixel(xx, yy, col)
