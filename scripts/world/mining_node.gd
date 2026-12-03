class_name MiningNode
extends "res://scripts/core/interactable.gd"
## Mineable crystal ore node in Cave & Dungeon; requires fantasy_pickaxe in InventoryManager.

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")

@export var required_tool_id: String = "fantasy_pickaxe"
@export var reward_item_id: String = "cave_crystal"
@export var bonus_item_id: String = "magic_dust"
@export var bonus_chance: float = 0.35

var is_mined: bool = false
var _rng := RandomNumberGenerator.new()

@onready var sprite: Sprite2D = get_parent().get_node_or_null("Sprite2D") as Sprite2D


func _ready() -> void:
	super._ready()
	_rng.randomize()
	var sm: Node = get_node_or_null("/root/SaveManager")
	var node_key: String = str(get_parent().name) if get_parent() != null else ""
	if sm != null and sm.has_method("is_node_mined") and sm.is_node_mined(node_key):
		if get_parent() != null:
			get_parent().queue_free()
		return
	_update_visual()


func can_interact(interactor: Node) -> bool:
	if is_mined or not super.can_interact(interactor):
		return false
	var msg := get_tree().get_first_node_in_group("message_box")
	if msg is MessageBoxScript and (msg as MessageBoxScript).is_open():
		return false
	return true


func _update_visual() -> void:
	if sprite != null:
		sprite.modulate = Color(0.45, 0.45, 0.5, 0.65) if is_mined else Color(1, 1, 1, 1)
	prompt_text = "Sudah Ditambang" if is_mined else "Tambang Kristal"


func _on_interact(_interactor: Node) -> void:
	if is_mined:
		return
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var msg := get_tree().get_first_node_in_group("message_box")
	if inv == null or not inv.has_item(required_tool_id, 1):
		if msg is MessageBoxScript:
			(msg as MessageBoxScript).show_message("Menambang", "Kamu membutuhkan Beliung Kristal! Beli di kios Mas Agung (Pandai Besi) di Pasar Desa.")
		return
	var selected_id: String = str(inv.get_selected_hotbar_item().get("item_id", ""))
	if selected_id != required_tool_id:
		if msg is MessageBoxScript:
			(msg as MessageBoxScript).show_message("Menambang", "Pilih Beliung Kristal di Hotbar terlebih dahulu untuk menambang!")
		return

	is_mined = true
	var sm: Node = get_node_or_null("/root/SaveManager")
	var node_key: String = str(get_parent().name) if get_parent() != null else ""
	if sm != null and sm.has_method("mark_node_mined"):
		sm.mark_node_mined(node_key)
	_update_visual()

	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("hoe")

	var obtained: Array[String] = []
	if inv.add_item(reward_item_id, 1) == 0:
		var d1 = inv.get_item_data(reward_item_id)
		obtained.append(d1.item_name if d1 != null else reward_item_id)

	if not bonus_item_id.is_empty() and _rng.randf() <= bonus_chance:
		if inv.add_item(bonus_item_id, 1) == 0:
			var d2 = inv.get_item_data(bonus_item_id)
			obtained.append(d2.item_name if d2 != null else bonus_item_id)

	if msg is MessageBoxScript:
		var text: String = ", ".join(obtained) if not obtained.is_empty() else "Tas penuh!"
		(msg as MessageBoxScript).show_message("Hasil Tambang", "Kamu menambang: %s!" % text)

	if get_parent() != null:
		get_parent().queue_free()
