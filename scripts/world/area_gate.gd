class_name AreaGate
extends Node2D
## Reusable 2.5D medieval area gate with separate Base (z=-1) and Overhead Roof (z=15)
## sprites so the Player walks underneath the archway, plus a smooth floating parchment
## destination sign that fades in when the Player approaches!

@export var gate_texture: Texture2D
@export var sprite_scale: Vector2 = Vector2.ONE
@export var is_horizontal: bool = false
@export var flip_h: bool = false
@export var show_floating_label: bool = false
@export var destination_title: String = ""
@export var destination_subtitle: String = ""
@export var detect_radius: float = 88.0
@export var label_offset: Vector2 = Vector2(-28, -54)
@export var pillar_collision_enabled: bool = true

var _base_sprite: Sprite2D
var _over_sprite: Sprite2D
var _bottom_pillar_sprite: Sprite2D
var _label_root: Node2D
var _label_alpha: float = 0.0
var _time: float = 0.0
var _player_ref: Node2D


func _ready() -> void:
	y_sort_enabled = true
	_build_sprites()
	if pillar_collision_enabled:
		_build_pillar_colliders()
	if show_floating_label and not destination_title.is_empty():
		_build_floating_label()


func _build_sprites() -> void:
	if gate_texture == null:
		return
	var half_w: int = int(gate_texture.get_width() / 2)
	var h: int = gate_texture.get_height()
	var half_h: float = float(h) * 0.5

	if is_horizontal:
		# Horizontal N/S archway (160x96): Left half = Y-sorted left & right pillars, Right half = Overhead lintel/roof.
		var anchor_y: float = 18.0
		_base_sprite = Sprite2D.new()
		_base_sprite.name = "BasePillars"
		_base_sprite.texture = gate_texture
		_base_sprite.region_enabled = true
		_base_sprite.region_rect = Rect2(0, 0, half_w, h)
		_base_sprite.scale = sprite_scale
		_base_sprite.flip_h = flip_h
		_base_sprite.position = Vector2(0.0, anchor_y * sprite_scale.y)
		_base_sprite.offset = Vector2(0.0, -anchor_y)
		_base_sprite.z_index = 0
		add_child(_base_sprite)

		_over_sprite = Sprite2D.new()
		_over_sprite.name = "OverheadArch"
		_over_sprite.texture = gate_texture
		_over_sprite.region_enabled = true
		_over_sprite.region_rect = Rect2(half_w, 0, half_w, h)
		_over_sprite.scale = sprite_scale
		_over_sprite.flip_h = flip_h
		_over_sprite.z_index = 15
		add_child(_over_sprite)
		return

	var split_y: int = clampi(int(round(67.0 * float(h) / 128.0)), 1, h - 1)

	_base_sprite = Sprite2D.new()
	_base_sprite.name = "BasePillars"
	_base_sprite.texture = gate_texture
	_base_sprite.region_enabled = true
	_base_sprite.region_rect = Rect2(0, 0, half_w, h)
	_base_sprite.scale = sprite_scale
	_base_sprite.flip_h = flip_h
	_base_sprite.z_index = -1
	add_child(_base_sprite)

	# Upper roof & arch stay overhead (z_index = 15) so the player walks underneath.
	_over_sprite = Sprite2D.new()
	_over_sprite.name = "OverheadArch"
	_over_sprite.texture = gate_texture
	_over_sprite.region_enabled = true
	_over_sprite.region_rect = Rect2(half_w, 0, half_w, split_y)
	_over_sprite.scale = sprite_scale
	_over_sprite.flip_h = flip_h
	_over_sprite.position = Vector2(0.0, (-half_h + float(split_y) * 0.5) * sprite_scale.y)
	_over_sprite.z_index = 15
	add_child(_over_sprite)

	# Bottom pillar is Y-sorted at its stone base (cy = +29) so the player renders
	# in front when standing south of it and behind when passing through the arch.
	var bot_h: int = h - split_y
	var anchor_y: float = 29.0
	var bot_center_y: float = -half_h + float(split_y) + float(bot_h) * 0.5
	_bottom_pillar_sprite = Sprite2D.new()
	_bottom_pillar_sprite.name = "BottomPillarSprite"
	_bottom_pillar_sprite.texture = gate_texture
	_bottom_pillar_sprite.region_enabled = true
	_bottom_pillar_sprite.region_rect = Rect2(half_w, split_y, half_w, bot_h)
	_bottom_pillar_sprite.scale = sprite_scale
	_bottom_pillar_sprite.flip_h = flip_h
	_bottom_pillar_sprite.position = Vector2(0.0, anchor_y * sprite_scale.y)
	_bottom_pillar_sprite.offset = Vector2(0.0, bot_center_y - anchor_y)
	_bottom_pillar_sprite.z_index = 0
	add_child(_bottom_pillar_sprite)


func _build_pillar_colliders() -> void:
	var body := StaticBody2D.new()
	body.name = "PillarColliders"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)

	if is_horizontal:
		var left_shape := CollisionShape2D.new()
		left_shape.name = "LeftPillar"
		var left_rect := RectangleShape2D.new()
		left_rect.size = Vector2(16.0 * sprite_scale.x, 12.0 * sprite_scale.y)
		left_shape.shape = left_rect
		left_shape.position = Vector2(-24.0 * sprite_scale.x, 12.0 * sprite_scale.y)
		body.add_child(left_shape)

		var right_shape := CollisionShape2D.new()
		right_shape.name = "RightPillar"
		var right_rect := RectangleShape2D.new()
		right_rect.size = Vector2(16.0 * sprite_scale.x, 12.0 * sprite_scale.y)
		right_shape.shape = right_rect
		right_shape.position = Vector2(24.0 * sprite_scale.x, 12.0 * sprite_scale.y)
		body.add_child(right_shape)
		return

	var top_shape := CollisionShape2D.new()
	top_shape.name = "TopPillar"
	var top_rect := RectangleShape2D.new()
	top_rect.size = Vector2(16.0 * sprite_scale.x, 12.0 * sprite_scale.y)
	top_shape.shape = top_rect
	top_shape.position = Vector2(0.0, -23.0 * sprite_scale.y)
	body.add_child(top_shape)

	var bot_shape := CollisionShape2D.new()
	bot_shape.name = "BottomPillar"
	var bot_rect := RectangleShape2D.new()
	bot_rect.size = Vector2(16.0 * sprite_scale.x, 12.0 * sprite_scale.y)
	bot_shape.shape = bot_rect
	bot_shape.position = Vector2(0.0, 24.0 * sprite_scale.y)
	body.add_child(bot_shape)


func _build_floating_label() -> void:
	_label_root = Node2D.new()
	_label_root.name = "DestinationBadge"
	_label_root.position = label_offset
	_label_root.z_index = 40
	_label_root.modulate = Color(1, 1, 1, 0)
	add_child(_label_root)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.87, 0.69, 0.94)
	sb.border_color = Color(0.38, 0.23, 0.13, 1.0)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 0)
	panel.add_child(vbox)

	var title_lbl := Label.new()
	title_lbl.text = destination_title
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 7)
	title_lbl.add_theme_color_override("font_color", Color(0.24, 0.14, 0.08, 1.0))
	vbox.add_child(title_lbl)

	if not destination_subtitle.is_empty():
		var sub_lbl := Label.new()
		sub_lbl.text = destination_subtitle
		sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub_lbl.add_theme_font_size_override("font_size", 5)
		sub_lbl.add_theme_color_override("font_color", Color(0.45, 0.30, 0.16, 1.0))
		vbox.add_child(sub_lbl)

	# Center panel horizontally on _label_root
	panel.position = Vector2(-42, -10)
	_label_root.add_child(panel)


func _process(delta: float) -> void:
	if _label_root == null:
		return
	_time += delta
	if _player_ref == null or not is_instance_valid(_player_ref):
		var root_node: Node = get_tree().current_scene
		if root_node != null:
			_player_ref = root_node.get_node_or_null("Player") as Node2D

	var target_alpha: float = 0.0
	if _player_ref != null:
		var dist: float = global_position.distance_to(_player_ref.global_position)
		if dist <= detect_radius:
			target_alpha = 1.0

	_label_alpha = move_toward(_label_alpha, target_alpha, delta * 5.0)
	if _label_root != null:
		_label_root.modulate.a = _label_alpha
		_label_root.position.y = label_offset.y + sin(_time * 3.0) * 1.2
