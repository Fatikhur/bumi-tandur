class_name Signpost
extends "res://scripts/core/interactable.gd"
## Reusable signpost interactable that displays its text in MessageBox.

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")

@export var title_text: String = "Papan Petunjuk"
@export_multiline var message_text: String = "Selamat datang di Bumi Tandur!"


func can_interact(interactor: Node) -> bool:
	if not super.can_interact(interactor):
		return false
	var msg_box := _get_message_box()
	if msg_box != null and msg_box.is_open():
		return false
	return true


func _on_interact(_interactor: Node) -> void:
	var msg_box := _get_message_box()
	if msg_box != null:
		msg_box.show_message(title_text, message_text)


func _get_message_box() -> MessageBoxScript:
	var node: Node = get_tree().get_first_node_in_group("message_box")
	if node is MessageBoxScript:
		return node as MessageBoxScript
	return null
