class_name InteractionPrompt
extends CanvasLayer
## Displays a contextual "[E] <Action>" prompt when an Interactable is targeted.

const Interactor := preload("res://scripts/player/interactor.gd")
const Interactable := preload("res://scripts/core/interactable.gd")

@onready var panel: PanelContainer = $Anchor/PanelContainer
@onready var label: Label = $Anchor/PanelContainer/MarginContainer/Label


func _ready() -> void:
	panel.visible = false


func bind_interactor(interactor: Interactor) -> void:
	if interactor == null:
		return
	if not interactor.target_changed.is_connected(_on_target_changed):
		interactor.target_changed.connect(_on_target_changed)
	_on_target_changed(interactor.current_target)


func _on_target_changed(interactable: Interactable) -> void:
	if interactable == null:
		panel.visible = false
		return
	label.text = "[E] %s" % interactable.get_prompt_text()
	panel.visible = true
