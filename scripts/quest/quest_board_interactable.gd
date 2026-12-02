class_name QuestBoardInteractable
extends "res://scripts/core/interactable.gd"
## Opens the Adventurer Guild QuestBoardUI when interacted with.

const QuestBoardUIScript := preload("res://scripts/ui/quest_board_ui.gd")
const MessageBoxScript := preload("res://scripts/ui/message_box.gd")


func can_interact(interactor: Node) -> bool:
	if not super.can_interact(interactor):
		return false
	var msg := get_tree().get_first_node_in_group("message_box")
	if msg is MessageBoxScript and (msg as MessageBoxScript).is_open():
		return false
	var qb := get_tree().get_first_node_in_group("quest_board_ui")
	if qb is QuestBoardUIScript and (qb as QuestBoardUIScript).is_open():
		return false
	return true


func _on_interact(_interactor: Node) -> void:
	var qb := get_tree().get_first_node_in_group("quest_board_ui")
	if qb is QuestBoardUIScript:
		(qb as QuestBoardUIScript).open(true)
