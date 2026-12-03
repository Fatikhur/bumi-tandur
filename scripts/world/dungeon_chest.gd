class_name DungeonChest
extends "res://scripts/core/interactable.gd"
## One-time treasure chest inside Cave & Dungeon; grants gold/items via EconomyManager & InventoryManager.

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")

@export var chest_id: String = "dungeon_chest_1"
@export var reward_gold: int = 80
@export var reward_item_id: String = ""
@export var reward_item_count: int = 0

var is_opened: bool = false

@onready var sprite: Sprite2D = get_parent().get_node_or_null("Sprite2D") as Sprite2D


func _ready() -> void:
	super._ready()
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("is_chest_opened") and sm.is_chest_opened(chest_id):
		is_opened = true
	_update_visual()


func can_interact(interactor: Node) -> bool:
	if is_opened or not super.can_interact(interactor):
		return false
	var msg := get_tree().get_first_node_in_group("message_box")
	if msg is MessageBoxScript and (msg as MessageBoxScript).is_open():
		return false
	return true


func set_opened(opened: bool) -> void:
	is_opened = opened
	_update_visual()


func _update_visual() -> void:
	if sprite != null:
		sprite.region_rect = Rect2(104 if is_opened else 80, 0, 24, 24)
	prompt_text = "Peti Kosong" if is_opened else "Buka Peti Harta"


func _on_interact(_interactor: Node) -> void:
	if is_opened:
		return
	set_opened(true)
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("mark_chest_opened"):
		sm.mark_chest_opened(chest_id)

	var parts: Array[String] = []
	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null and reward_gold > 0:
		econ.add_money(reward_gold)
		parts.append("%d G" % reward_gold)

	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null and not reward_item_id.is_empty() and reward_item_count > 0:
		inv.add_item(reward_item_id, reward_item_count)
		var data = inv.get_item_data(reward_item_id)
		var item_name: String = data.item_name if data != null else reward_item_id
		parts.append("%s x%d" % [item_name, reward_item_count])

	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("coin")

	var msg := get_tree().get_first_node_in_group("message_box")
	if msg is MessageBoxScript:
		var summary: String = ", ".join(parts) if not parts.is_empty() else "Harta karun!"
		(msg as MessageBoxScript).show_message("Peti Harta Karun", "Kamu menemukan: %s!" % summary)
