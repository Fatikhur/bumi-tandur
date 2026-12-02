class_name PauseMenu
extends CanvasLayer
## Esc game menu providing Resume, Save Game, Load Save, and Quit options.

signal opened
signal closed
signal save_requested
signal load_requested

@onready var panel: PanelContainer = $Center/Panel
@onready var status_label: Label = $Center/Panel/Margin/VBox/StatusLabel
@onready var resume_btn: Button = $Center/Panel/Margin/VBox/ResumeBtn
@onready var save_btn: Button = $Center/Panel/Margin/VBox/SaveBtn
@onready var load_btn: Button = $Center/Panel/Margin/VBox/LoadBtn
@onready var mute_btn: Button = $Center/Panel/Margin/VBox/MuteBtn
@onready var quit_btn: Button = $Center/Panel/Margin/VBox/QuitBtn


func _ready() -> void:
	layer = 15
	panel.visible = false
	resume_btn.pressed.connect(close)
	save_btn.pressed.connect(_on_save_pressed)
	load_btn.pressed.connect(_on_load_pressed)
	mute_btn.pressed.connect(_on_mute_pressed)
	quit_btn.pressed.connect(func() -> void: get_tree().quit())

	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.mute_changed.connect(func(_m: bool) -> void: _refresh_mute_label())
		_refresh_mute_label()


func is_open() -> bool:
	return panel.visible


func open(initial_hint: String = "") -> void:
	var sm: Node = get_node_or_null("/root/SaveManager")
	load_btn.disabled = (sm == null or not sm.has_save())
	status_label.text = initial_hint
	panel.visible = true
	resume_btn.grab_focus()
	opened.emit()


func close() -> void:
	if not panel.visible:
		return
	panel.visible = false
	closed.emit()


func set_status(msg: String) -> void:
	status_label.text = msg


func _on_save_pressed() -> void:
	save_requested.emit()
	var sm: Node = get_node_or_null("/root/SaveManager")
	load_btn.disabled = (sm == null or not sm.has_save())


func _on_load_pressed() -> void:
	load_requested.emit()
	close()


func _on_mute_pressed() -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.toggle_mute()
		_refresh_mute_label()


func _refresh_mute_label() -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and mute_btn != null:
		mute_btn.text = "Suara: Mati [M]" if am.is_muted else "Suara: Nyala [M]"
