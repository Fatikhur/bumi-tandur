class_name MinimapUI
extends CanvasLayer
## Top-right circular real-time minimap displaying terrain, player icon, and NPC icons.

const TILE_SIZE: int = 16

@onready var map_frame: Control = $TopRight/CircleClip
@onready var terrain_rect: TextureRect = $TopRight/CircleClip/TerrainTex
@onready var markers_layer: Control = $TopRight/CircleClip/Markers

var _player: Node2D = null
var _world_rect_px: Rect2 = Rect2(0, 0, 448, 288)
var _player_dot: ColorRect
var _npc_dots: Array[Dictionary] = []


func _ready() -> void:
	layer = 4
	_create_player_dot()


func _create_player_dot() -> void:
	_player_dot = ColorRect.new()
	_player_dot.size = Vector2(5, 5)
	_player_dot.color = Color(1.0, 1.0, 1.0, 1.0)
	_player_dot.z_index = 10
	_player_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner := ColorRect.new()
	inner.size = Vector2(3, 3)
	inner.position = Vector2(1, 1)
	inner.color = Color(0.92, 0.16, 0.14, 1.0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_player_dot.add_child(inner)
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
		_player_dot.position = _world_to_minimap(_player.global_position, frame_size) - Vector2(2.5, 2.5)
	else:
		_player_dot.visible = false

	for entry in _npc_dots:
		var npc: Node2D = entry["node"] as Node2D
		var dot: ColorRect = entry["dot"] as ColorRect
		if is_instance_valid(npc) and is_instance_valid(dot):
			dot.visible = true
			dot.position = _world_to_minimap(npc.global_position, frame_size) - Vector2(2.0, 2.0)
		elif is_instance_valid(dot):
			dot.visible = false


func _world_to_minimap(world_pos: Vector2, frame_size: Vector2) -> Vector2:
	var nx: float = clampf((world_pos.x - _world_rect_px.position.x) / maxf(1.0, _world_rect_px.size.x), 0.0, 1.0)
	var ny: float = clampf((world_pos.y - _world_rect_px.position.y) / maxf(1.0, _world_rect_px.size.y), 0.0, 1.0)
	return Vector2(nx * frame_size.x, ny * frame_size.y)


func _rebuild_npc_dots(world_node: Node) -> void:
	for entry in _npc_dots:
		var d: ColorRect = entry["dot"] as ColorRect
		if is_instance_valid(d):
			d.queue_free()
	_npc_dots.clear()

	if world_node == null:
		return
	var npcs: Array[Node] = []
	_collect_npcs(world_node, npcs)
	for npc in npcs:
		if npc is Node2D:
			var dot := ColorRect.new()
			dot.size = Vector2(4, 4)
			dot.color = Color(0.18, 0.54, 0.96, 1.0)
			dot.z_index = 8
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var center := ColorRect.new()
			center.size = Vector2(2, 2)
			center.position = Vector2(1, 1)
			center.color = Color(0.98, 0.9, 0.42, 1.0)
			center.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.add_child(center)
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

	var is_interior: bool = ("house_interior" in scene_path)
	var img := Image.create(used.size.x, used.size.y, false, Image.FORMAT_RGBA8)
	for ty in range(used.size.y):
		for tx in range(used.size.x):
			var cell := Vector2i(used.position.x + tx, used.position.y + ty)
			var col := Color(0.28, 0.56, 0.24, 1.0)
			var base_atlas: Vector2i = base_layer.get_cell_atlas_coords(cell)
			if is_interior:
				if base_atlas == Vector2i(2, 0):
					col = Color(0.72, 0.34, 0.28, 1.0)
				elif base_atlas == Vector2i(0, 0) or base_atlas == Vector2i(3, 0):
					col = Color(0.66, 0.48, 0.3, 1.0)
				else:
					col = Color(0.32, 0.22, 0.14, 1.0)
			else:
				if base_atlas == Vector2i(0, 1):
					col = Color(0.24, 0.56, 0.82, 1.0)
				elif base_atlas == Vector2i(2, 0) or base_atlas == Vector2i(3, 0):
					col = Color(0.78, 0.58, 0.32, 1.0)
				elif base_atlas == Vector2i(3, 1):
					col = Color(0.62, 0.6, 0.56, 1.0)
				if wall_layer != null and wall_layer.get_cell_source_id(cell) != -1:
					col = Color(0.24, 0.36, 0.18, 1.0)
			img.set_pixel(tx, ty, col)

	terrain_rect.texture = ImageTexture.create_from_image(img)
