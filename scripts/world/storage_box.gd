class_name StorageBox
extends "res://scripts/core/interactable.gd"
## Opens the StorageUI chest panel for storing and retrieving items.


func can_interact(interactor: Node) -> bool:
	if not super.can_interact(interactor):
		return false
	var ui: Node = get_tree().get_first_node_in_group("storage_ui")
	if ui != null and ui.has_method("is_open") and ui.is_open():
		return false
	return true


func _on_interact(_interactor: Node) -> void:
	var ui: Node = get_tree().get_first_node_in_group("storage_ui")
	if ui != null and ui.has_method("open"):
		ui.open()
