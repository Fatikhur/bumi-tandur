class_name MessageBox
extends CanvasLayer
## Cozy game-style bottom dialog box supporting single messages and multi-line NPC dialogues.

signal opened
signal closed

@onready var panel: PanelContainer = $Anchor/PanelContainer
@onready var title_label: Label = $Anchor/PanelContainer/MarginContainer/VBoxContainer/TitleLabel
@onready var body_label: Label = $Anchor/PanelContainer/MarginContainer/VBoxContainer/BodyLabel
@onready var hint_label: Label = $Anchor/PanelContainer/MarginContainer/VBoxContainer/HintLabel

var _lines: Array[String] = []
var _line_index: int = 0


func _ready() -> void:
	add_to_group("message_box")
	layer = 10
	panel.visible = false


func is_open() -> bool:
	return panel.visible


func show_message(title: String, body: String) -> void:
	show_dialogue(title, [body])


func show_dialogue(speaker: String, lines: Array[String]) -> void:
	if lines.is_empty():
		return
	_lines = lines.duplicate()
	_line_index = 0
	title_label.text = speaker
	title_label.visible = not speaker.is_empty()
	_display_current_line()
	panel.visible = true
	opened.emit()


func close() -> void:
	if not panel.visible:
		return
	panel.visible = false
	_lines.clear()
	_line_index = 0
	closed.emit()


func _display_current_line() -> void:
	body_label.text = _lines[_line_index]
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("ui")
	if _line_index < _lines.size() - 1:
		hint_label.text = "[E] Lanjut (%d/%d)" % [_line_index + 1, _lines.size()]
	else:
		hint_label.text = "[E] Tutup"


func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		if _line_index < _lines.size() - 1:
			_line_index += 1
			_display_current_line()
		else:
			close()
		get_viewport().set_input_as_handled()
