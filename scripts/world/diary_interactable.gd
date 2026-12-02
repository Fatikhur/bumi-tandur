class_name DiaryInteractable
extends "res://scripts/core/interactable.gd"
## Saves the game via SaveManager and confirms in MessageBox.

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")


func can_interact(interactor: Node) -> bool:
	if not super.can_interact(interactor):
		return false
	var msg_box := _get_message_box()
	if msg_box != null and msg_box.is_open():
		return false
	return true


func _on_interact(interactor: Node) -> void:
	var sm: Node = get_node_or_null("/root/SaveManager")
	var ok: bool = false
	if sm != null:
		var pos: Vector2 = (interactor as Node2D).global_position if interactor is Node2D else Vector2(112, 120)
		ok = sm.save_game("res://scenes/world/house_interior.tscn", pos)
	var msg_box := _get_message_box()
	if msg_box != null:
		if ok:
			msg_box.show_message("Diary", "Progres permainan berhasil disimpan ke buku harian!")
		else:
			msg_box.show_message("Diary", "Gagal menyimpan progres permainan.")


func _get_message_box() -> MessageBoxScript:
	var node: Node = get_tree().get_first_node_in_group("message_box")
	if node is MessageBoxScript:
		return node as MessageBoxScript
	return null
