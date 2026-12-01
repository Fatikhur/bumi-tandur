class_name FarmPlot
extends Node2D
## Renders soil and crop visuals for a farmable grid region backed by FarmingManager.

const TILE_SIZE: int = 16
const SOIL_TEX_PATH: String = "res://assets/farming/soil_tiles.png"
const CROPS_TEX_PATH: String = "res://assets/crops/crops_placeholder.png"

@export var plot_rect: Rect2i = Rect2i(10, 6, 6, 4)

var _soil_tex: Texture2D
var _crops_tex: Texture2D
var _soil_sprites: Dictionary = {} # Vector2i -> Sprite2D
var _crop_sprites: Dictionary = {} # Vector2i -> Sprite2D
var _highlight: ColorRect


func _ready() -> void:
	add_to_group("farm_plot")
	if ResourceLoader.exists(SOIL_TEX_PATH):
		_soil_tex = load(SOIL_TEX_PATH) as Texture2D
	if ResourceLoader.exists(CROPS_TEX_PATH):
		_crops_tex = load(CROPS_TEX_PATH) as Texture2D
	_build_visual_grid()
	_create_highlight()

	var fm: Node = get_node_or_null("/root/FarmingManager")
	if fm != null:
		fm.register_farmable_rect(plot_rect)
		fm.plot_changed.connect(_refresh_cell)
		fm.plots_refreshed.connect(_refresh_all)
		_refresh_all()


func _build_visual_grid() -> void:
	for y in range(plot_rect.position.y, plot_rect.position.y + plot_rect.size.y):
		for x in range(plot_rect.position.x, plot_rect.position.x + plot_rect.size.x):
			var cell := Vector2i(x, y)
			var cell_center := Vector2(x * TILE_SIZE + TILE_SIZE * 0.5, y * TILE_SIZE + TILE_SIZE * 0.5)

			var soil := Sprite2D.new()
			soil.texture = _soil_tex
			soil.hframes = 3
			soil.vframes = 1
			soil.frame = 0
			soil.position = cell_center
			soil.z_index = -5
			soil.visible = false
			add_child(soil)
			_soil_sprites[cell] = soil

			var crop := Sprite2D.new()
			crop.texture = _crops_tex
			crop.hframes = 4
			crop.vframes = 2
			crop.position = cell_center + Vector2(0, -2)
			crop.visible = false
			add_child(crop)
			_crop_sprites[cell] = crop


func _create_highlight() -> void:
	_highlight = ColorRect.new()
	_highlight.size = Vector2(TILE_SIZE, TILE_SIZE)
	_highlight.color = Color(1.0, 1.0, 0.7, 0.28)
	_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_highlight.z_index = -4
	_highlight.visible = false
	add_child(_highlight)


func world_to_cell(world_pos: Vector2) -> Vector2i:
	return Vector2i(floori(world_pos.x / float(TILE_SIZE)), floori(world_pos.y / float(TILE_SIZE)))


func update_highlight(world_pos: Vector2) -> void:
	var cell: Vector2i = world_to_cell(world_pos)
	var fm: Node = get_node_or_null("/root/FarmingManager")
	if fm != null and fm.is_farmable(cell):
		_highlight.position = Vector2(cell.x * TILE_SIZE, cell.y * TILE_SIZE)
		_highlight.visible = true
	else:
		_highlight.visible = false


func play_fx(cell: Vector2i, fx_type: String) -> void:
	var center := Vector2(cell.x * TILE_SIZE + TILE_SIZE * 0.5, cell.y * TILE_SIZE + TILE_SIZE * 0.5)
	var color := Color(0.55, 0.36, 0.2, 1.0)
	if fx_type == "water":
		color = Color(0.42, 0.78, 0.98, 1.0)
	elif fx_type == "harvest":
		color = Color(0.98, 0.86, 0.36, 1.0)
	elif fx_type == "plant":
		color = Color(0.86, 0.72, 0.42, 1.0)

	var offsets: Array[Vector2] = [
		Vector2(-5, -4),
		Vector2(5, -5),
		Vector2(-4, 3),
		Vector2(4, 3),
	]
	for off in offsets:
		var dot := ColorRect.new()
		dot.size = Vector2(2, 2)
		dot.color = color
		dot.position = center - Vector2(1, 1)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.z_index = 5
		add_child(dot)

		var tween: Tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(dot, "position", dot.position + off, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(dot, "modulate:a", 0.0, 0.26)
		tween.chain().tween_callback(dot.queue_free)


func _refresh_all() -> void:
	for cell in _soil_sprites.keys():
		_refresh_cell(cell)


func _refresh_cell(cell: Vector2i) -> void:
	if not _soil_sprites.has(cell):
		return
	var fm: Node = get_node_or_null("/root/FarmingManager")
	if fm == null:
		return

	var plot: Dictionary = fm.get_plot(cell)
	if plot.is_empty():
		return

	var soil: Sprite2D = _soil_sprites[cell]
	if plot["tilled"]:
		soil.visible = true
		soil.frame = 2 if plot["watered"] else 1
	else:
		soil.visible = false

	var crop: Sprite2D = _crop_sprites[cell]
	var crop_id: String = plot["crop_id"]
	if crop_id.is_empty():
		crop.visible = false
	else:
		var crop_data = fm.get_crop_data(crop_id)
		if crop_data != null:
			var stage: int = fm.get_crop_stage(cell)
			crop.frame_coords = Vector2i(stage, crop_data.sprite_row)
			crop.visible = true
		else:
			crop.visible = false
