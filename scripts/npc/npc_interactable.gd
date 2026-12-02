class_name NPCInteractable
extends "res://scripts/core/interactable.gd"
## Interactable child for an NPC; forwards interaction to parent NPC node.

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")
const ShopUIScript := preload("res://scripts/ui/shop_ui.gd")


func can_interact(interactor: Node) -> bool:
	if not super.can_interact(interactor):
		return false
	var msg_box := get_tree().get_first_node_in_group("message_box")
	if msg_box is MessageBoxScript and (msg_box as MessageBoxScript).is_open():
		return false
	var shop_ui := get_tree().get_first_node_in_group("shop_ui")
	if shop_ui is ShopUIScript and (shop_ui as ShopUIScript).is_open():
		return false
	return true


func _on_interact(interactor: Node) -> void:
	var npc := get_parent()
	if npc != null and npc.has_method("talk_to"):
		npc.talk_to(interactor)
