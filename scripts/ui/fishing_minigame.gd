class_name FishingMinigame
extends CanvasLayer
## Timing-bar fishing minigame: hit E/Space/F/Click when the moving bar enters the target box.

signal finished(success: bool)

const TRACK_WIDTH: float = 180.0
const CURSOR_WIDTH: float = 6.0
const TARGET_WIDTH: float = 36.0
const SWEEP_SPEED: float = 210.0
const MAX_DURATION: float = 6.5

@onready var panel: PanelContainer = $Anchor/Panel
@onready var hint_label: Label = $Anchor/Panel/Margin/VBox/HintLabel
@onready var track: ColorRect = $Anchor/Panel/Margin/VBox/Track
@onready var target_box: ColorRect = $Anchor/Panel/Margin/VBox/Track/TargetBox
@onready var cursor_bar: ColorRect = $Anchor/Panel/Margin/VBox/Track/CursorBar

var _active: bool = false
var _cursor_x: float = 0.0
var _dir: float = 1.0
var _target_x: float = 70.0
var _elapsed: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("fishing_minigame")
	layer = 9
	_rng.randomize()
	panel.visible = false


func is_open() -> bool:
	return _active


func show_waiting() -> void:
	_active = false
	hint_label.text = "Menunggu ikan..."
	track.visible = false
	panel.visible = true


func hide_ui() -> void:
	_active = false
	panel.visible = false


func start_minigame() -> void:
	_target_x = _rng.randf_range(24.0, TRACK_WIDTH - TARGET_WIDTH - 24.0)
	target_box.position.x = _target_x
	target_box.size.x = TARGET_WIDTH
	_cursor_x = 0.0
	_dir = 1.0
	_elapsed = 0.0
	cursor_bar.position.x = _cursor_x
	hint_label.text = "Ada yang menggigit! Tekan [E / Spasi] di kotak hijau"
	track.visible = true
	_active = true
	panel.visible = true


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= MAX_DURATION:
		_complete(false)
		return

	_cursor_x += _dir * SWEEP_SPEED * delta
	if _cursor_x >= TRACK_WIDTH - CURSOR_WIDTH:
		_cursor_x = TRACK_WIDTH - CURSOR_WIDTH
		_dir = -1.0
	elif _cursor_x <= 0.0:
		_cursor_x = 0.0
		_dir = 1.0
	cursor_bar.position.x = _cursor_x


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	var triggered: bool = (
		event.is_action_pressed("interact")
		or event.is_action_pressed("use_tool")
		or event.is_action_pressed("ui_accept")
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	)
	if triggered:
		get_viewport().set_input_as_handled()
		_complete(is_cursor_in_target())


func is_cursor_in_target() -> bool:
	var cursor_center: float = _cursor_x + CURSOR_WIDTH * 0.5
	return cursor_center >= (_target_x - 2.0) and cursor_center <= (_target_x + TARGET_WIDTH + 2.0)


func _complete(success: bool) -> void:
	_active = false
	panel.visible = false
	finished.emit(success)
