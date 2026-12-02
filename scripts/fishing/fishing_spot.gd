class_name FishingSpot
extends "res://scripts/core/interactable.gd"
## Pond fishing spot that uses the player's fishing rod to catch fish into InventoryManager.

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")

signal fish_caught(fish_id: String)

var _is_fishing: bool = false
var _rng := RandomNumberGenerator.new()

@onready var bobber: ColorRect = $Bobber
@onready var status_label: Label = $StatusLabel


func _ready() -> void:
	super._ready()
	_rng.randomize()
	if bobber != null:
		bobber.visible = false
	if status_label != null:
		status_label.visible = false


func can_interact(interactor: Node) -> bool:
	if _is_fishing or not super.can_interact(interactor):
		return false
	var msg_box := _get_message_box()
	if msg_box != null and msg_box.is_open():
		return false
	return true


func _on_interact(interactor: Node) -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null or not inv.has_item("fishing_rod", 1):
		var msg := _get_message_box()
		if msg != null:
			msg.show_message("Memancing", "Kamu membutuhkan Pancingan untuk memancing di sini.")
		return

	_start_fishing(interactor)


func _start_fishing(interactor: Node) -> void:
	_is_fishing = true
	if interactor != null:
		interactor.set_physics_process(false)

	if bobber != null:
		bobber.visible = true
	if status_label != null:
		status_label.text = "Menunggu ikan..."
		status_label.visible = true

	await get_tree().create_timer(1.6).timeout

	if bobber != null:
		bobber.visible = false
	if status_label != null:
		status_label.visible = false

	if is_instance_valid(interactor):
		interactor.set_physics_process(true)
	_is_fishing = false

	var caught_id: String = roll_catch()
	var msg := _get_message_box()
	if caught_id.is_empty():
		if msg != null:
			msg.show_message("Memancing", "Ikannya lepas! Coba lempar pancing lagi.")
		return

	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		var leftover: int = inv.add_item(caught_id, 1)
		var item_data = inv.get_item_data(caught_id)
		var fish_name: String = item_data.item_name if item_data != null else caught_id
		var sell_val: int = item_data.sell_price if item_data != null else 0
		if leftover == 0:
			fish_caught.emit(caught_id)
			var am: Node = get_node_or_null("/root/AudioManager")
			if am != null:
				am.play_sfx("catch")
			if msg != null:
				msg.show_message("Hasil Tangkapan", "Kamu mendapatkan %s! (Nilai jual: %d G)" % [fish_name, sell_val])
		elif msg != null:
			msg.show_message("Tas Penuh", "Kamu menangkap %s, tetapi tasmu penuh!" % fish_name)


func roll_catch() -> String:
	var r: float = _rng.randf()
	if r < 0.15:
		return ""
	if r < 0.57:
		return "fish_nila"
	if r < 0.87:
		return "fish_lele"
	return "fish_mas"


func _get_message_box() -> MessageBoxScript:
	var node: Node = get_tree().get_first_node_in_group("message_box")
	if node is MessageBoxScript:
		return node as MessageBoxScript
	return null
