class_name AreaGate
extends Node2D
## Reusable 2.5D medieval area gate with separate Base (z=-1) and Overhead Roof (z=15)
## sprites so the Player walks underneath the archway, plus a smooth floating parchment
## destination sign that fades in when the Player approaches!

@export var gate_texture: Texture2D
@export var sprite_scale: Vector2 = Vector2.ONE
@export var destination_title: String = "Alun-Alun Desa"
@export var destination_subtitle: String = "Pasar, Plaza & Warga"
@export var detect_radius: float = 88.0
@export var label_offset: Vector2 = Vector2(-28, -54)

var _base_sprite: Sprite2D
var _over_sprite: Sprite2D
var _label_root: Node2D
var _label_alpha: float = 0.0
var _time: float = 0.0
var _player_ref: Node2D


func _ready() -> void:
	_build_sprites()
	_build_floating_label()


func _build_sprites() -> void:
	if gate_texture == null:
		return
	var half_w: int = int(gate_texture.get_width() / 2)
	var h: int = gate_texture.get_height()

	_base_sprite = Sprite2D.new()
	_base_sprite.name = "BasePillars"
	_base_sprite.texture = gate_texture
	_base_sprite.region_enabled = true
	_base_sprite.region_rect = Rect2(0, 0, half_w, h)
	_base_sprite.scale = sprite_scale
	_base_sprite.z_index = -1
	add_child(_base_sprite)

	_over_sprite = Sprite2D.new()
	_over_sprite.name = "OverheadArch"
	_over_sprite.texture = gate_texture
	_over_sprite.region_enabled = true
	_over_sprite.region_rect = Rect2(half_w, 0, half_w, h)
	_over_sprite.scale = sprite_scale
	_over_sprite.z_index = 15
	add_child(_over_sprite)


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
