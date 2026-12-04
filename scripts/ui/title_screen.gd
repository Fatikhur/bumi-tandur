class_name TitleScreen
extends Control
## Medieval fantasy RPG Title Screen for Bumi Tandur.
## Inspired by classic JRPG title layouts with a glowing golden selection bar,
## keyboard + mouse navigation, controls modal, audio toggle, and smooth transitions.

const MAIN_SCENE_PATH: String = "res://scenes/main/main.tscn"

const COLOR_SELECTED := Color(1.0, 0.98, 0.88, 1.0)
const COLOR_UNSELECTED := Color(0.76, 0.86, 0.98, 0.95)
const COLOR_DISABLED := Color(0.46, 0.49, 0.55, 0.55)

@onready var bg_rect: TextureRect = $Background
@onready var title_label: Label = $TitleBox/TitleLabel
@onready var subtitle_label: Label = $TitleBox/SubtitleLabel
@onready var menu_box: VBoxContainer = $MenuVBox
@onready var selection_glow: TextureRect = $SelectionGlow
@onready var dust_particles: CPUParticles2D = $DustParticles
@onready var controls_overlay: Control = $ControlsOverlay
@onready var controls_close_btn: Button = $ControlsOverlay/CenterContainer/Panel/Margin/VBox/CloseButton
@onready var fade_rect: ColorRect = $FadeRect

var _menu_buttons: Array[Button] = []
var _selected_index: int = 0
var _is_transitioning: bool = false
var _glow_tween: Tween = null
var _pulse_time: float = 0.0
var _has_save: bool = false


func _ready() -> void:
	_has_save = _check_has_save()
	_setup_selection_glow_texture()
	_setup_dust_particles()
	_setup_menu_buttons()
	if controls_overlay != null:
		controls_overlay.visible = false
	if controls_close_btn != null:
		controls_close_btn.pressed.connect(_close_controls)

	# Fade in smoothly from black
	if fade_rect != null:
		fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
		var t_in: Tween = create_tween()
		t_in.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t_in.tween_property(fade_rect, "color:a", 0.0, 0.55)

	# Gentle title entrance animation
	if title_label != null:
		title_label.modulate.a = 0.0
		var t_title: Tween = create_tween()
		t_title.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t_title.tween_property(title_label, "modulate:a", 1.0, 0.75)
	if subtitle_label != null:
		subtitle_label.modulate.a = 0.0
		var t_sub: Tween = create_tween()
		t_sub.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t_sub.tween_interval(0.2)
		t_sub.tween_property(subtitle_label, "modulate:a", 1.0, 0.65)

	# Default selection: Continue if save exists, else New Game
	_selected_index = 1 if _has_save else 0
	call_deferred("_snap_glow_to_selected")
	_refresh_menu_visuals()


func _process(delta: float) -> void:
	_pulse_time += delta
	if selection_glow != null and selection_glow.visible:
		var pulse: float = 0.86 + 0.14 * sin(_pulse_time * 3.0)
		selection_glow.modulate = Color(1.0, 0.96, 0.86, pulse)


func _unhandled_input(event: InputEvent) -> void:
	if _is_transitioning:
		return

	if controls_overlay != null and controls_overlay.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
			_close_controls()
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		_move_selection(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		_move_selection(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		_activate_selected()
		get_viewport().set_input_as_handled()


func _check_has_save() -> bool:
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("has_save"):
		return bool(sm.has_save())
	return false


func _setup_selection_glow_texture() -> void:
	if selection_glow == null:
		return
	var w: int = 240
	var h: int = 24
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cx: float = float(w) * 0.5
	var cy: float = float(h) * 0.5
	for y in range(h):
		var dy: float = absf(float(y) - cy) / cy
		var vy: float = pow(maxf(0.0, 1.0 - dy), 1.7)
		for x in range(w):
			var dx: float = absf(float(x) - cx) / cx
			var vx: float = pow(maxf(0.0, 1.0 - dx), 1.5)
			var a: float = clampf(vx * vy * 0.92, 0.0, 1.0)
			# Warm glowing Tales-style amber-gold gradient
			var r: float = lerpf(0.82, 1.0, vy)
			var g: float = lerpf(0.46, 0.78, vy * vx)
			var b: float = lerpf(0.08, 0.24, vy * vx)
			img.set_pixel(x, y, Color(r, g, b, a))
	selection_glow.texture = ImageTexture.create_from_image(img)


func _setup_dust_particles() -> void:
	if dust_particles == null:
		return
	dust_particles.amount = 26
	dust_particles.lifetime = 6.5
	dust_particles.preprocess = 3.0
	dust_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust_particles.emission_rect_extents = Vector2(320, 180)
	dust_particles.direction = Vector2(-0.6, 0.35)
	dust_particles.spread = 35.0
	dust_particles.gravity = Vector2(-2.0, -3.0)
	dust_particles.initial_velocity_min = 4.0
	dust_particles.initial_velocity_max = 12.0
	dust_particles.scale_amount_min = 1.0
	dust_particles.scale_amount_max = 2.4
	dust_particles.color = Color(1.0, 0.88, 0.54, 0.42)
	dust_particles.emitting = true


func _setup_menu_buttons() -> void:
	_menu_buttons.clear()
	if menu_box == null:
		return
	var idx: int = 0
	for child in menu_box.get_children():
		if child is Button:
			var btn: Button = child as Button
			btn.focus_mode = Control.FOCUS_NONE
			btn.flat = true
			if btn.name == "ContinueButton":
				btn.disabled = not _has_save
			elif btn.name == "AudioButton":
				_update_audio_button_label(btn)
			var captured_idx: int = idx
			btn.mouse_entered.connect(func() -> void: _on_button_hover(captured_idx))
			btn.pressed.connect(func() -> void: _on_button_pressed(captured_idx))
			_menu_buttons.append(btn)
			idx += 1


func _on_button_hover(index: int) -> void:
	if _is_transitioning or (controls_overlay != null and controls_overlay.visible):
		return
	if index < 0 or index >= _menu_buttons.size():
		return
	if _menu_buttons[index].disabled:
		return
	if _selected_index != index:
		_selected_index = index
		_play_ui_sfx()
		_refresh_menu_visuals()
		_animate_glow_to_selected()


func _on_button_pressed(index: int) -> void:
	if _is_transitioning:
		return
	if index < 0 or index >= _menu_buttons.size():
		return
	if _menu_buttons[index].disabled:
		return
	_selected_index = index
	_refresh_menu_visuals()
	_animate_glow_to_selected()
	_activate_selected()


func _move_selection(step: int) -> void:
	if _menu_buttons.is_empty():
		return
	var count: int = _menu_buttons.size()
	var next_idx: int = _selected_index
	for _i in range(count):
		next_idx = posmod(next_idx + step, count)
		if not _menu_buttons[next_idx].disabled:
			break
	if next_idx != _selected_index:
		_selected_index = next_idx
		_play_ui_sfx()
		_refresh_menu_visuals()
		_animate_glow_to_selected()


func _refresh_menu_visuals() -> void:
	for i in range(_menu_buttons.size()):
		var btn: Button = _menu_buttons[i]
		if btn.disabled:
			btn.add_theme_color_override("font_color", COLOR_DISABLED)
			btn.add_theme_color_override("font_disabled_color", COLOR_DISABLED)
		elif i == _selected_index:
			btn.add_theme_color_override("font_color", COLOR_SELECTED)
			btn.add_theme_color_override("font_hover_color", COLOR_SELECTED)
			btn.add_theme_color_override("font_pressed_color", COLOR_SELECTED)
		else:
			btn.add_theme_color_override("font_color", COLOR_UNSELECTED)
			btn.add_theme_color_override("font_hover_color", COLOR_SELECTED)
			btn.add_theme_color_override("font_pressed_color", COLOR_SELECTED)


func _get_target_glow_position() -> Vector2:
	if _selected_index < 0 or _selected_index >= _menu_buttons.size():
		return Vector2.ZERO
	var btn: Button = _menu_buttons[_selected_index]
	var btn_rect: Rect2 = btn.get_global_rect()
	var glow_size: Vector2 = selection_glow.size
	return Vector2(
		btn_rect.position.x + (btn_rect.size.x - glow_size.x) * 0.5,
		btn_rect.position.y + (btn_rect.size.y - glow_size.y) * 0.5
	)


func _snap_glow_to_selected() -> void:
	if selection_glow == null or _menu_buttons.is_empty():
		return
	selection_glow.global_position = _get_target_glow_position()


func _animate_glow_to_selected() -> void:
	if selection_glow == null or _menu_buttons.is_empty():
		return
	var target: Vector2 = _get_target_glow_position()
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()
	_glow_tween = create_tween()
	_glow_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_glow_tween.tween_property(selection_glow, "global_position", target, 0.14)


func _activate_selected() -> void:
	if _selected_index < 0 or _selected_index >= _menu_buttons.size():
		return
	var btn: Button = _menu_buttons[_selected_index]
	if btn.disabled:
		return
	_play_ui_sfx()
	match btn.name:
		"NewGameButton":
			_start_game(false)
		"ContinueButton":
			_start_game(true)
		"ControlsButton":
			_open_controls()
		"AudioButton":
			_toggle_audio(btn)
		"QuitButton":
			_quit_game()


func _start_game(load_save: bool) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm != null:
		if "pending_load_on_start" in sm:
			sm.pending_load_on_start = load_save
		if not load_save and sm.has_method("reset_for_new_game"):
			sm.reset_for_new_game()

	if fade_rect != null:
		var t_out: Tween = create_tween()
		t_out.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t_out.tween_property(fade_rect, "color:a", 1.0, 0.38)
		await t_out.finished

	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _open_controls() -> void:
	if controls_overlay != null:
		controls_overlay.visible = true
		controls_overlay.modulate.a = 0.0
		var t: Tween = create_tween()
		t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t.tween_property(controls_overlay, "modulate:a", 1.0, 0.18)


func _close_controls() -> void:
	if controls_overlay == null:
		return
	_play_ui_sfx()
	var t: Tween = create_tween()
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(controls_overlay, "modulate:a", 0.0, 0.14)
	await t.finished
	controls_overlay.visible = false


func _toggle_audio(btn: Button) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("toggle_mute"):
		am.toggle_mute()
	_update_audio_button_label(btn)


func _update_audio_button_label(btn: Button) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	var muted: bool = (am != null and "is_muted" in am and bool(am.is_muted))
	btn.text = "Suara: Mati" if muted else "Suara: Aktif"


func _quit_game() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	if fade_rect != null:
		var t_out: Tween = create_tween()
		t_out.tween_property(fade_rect, "color:a", 1.0, 0.25)
		await t_out.finished
	get_tree().quit()


func _play_ui_sfx() -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_sfx"):
		am.play_sfx("ui")
