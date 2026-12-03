class_name FishingSpot
extends "res://scripts/core/interactable.gd"
## Pond-wide fishing area with directional cast, timing-bar minigame, and catch popup.

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")
const FishingMinigameScript := preload("res://scripts/ui/fishing_minigame.gd")
const ITEMS_TEX_PATH: String = "res://assets/items/items_placeholder.png"

@export var water_rect: Rect2 = Rect2(326.0, 214.0, 52.0, 36.0)

signal fish_caught(fish_id: String)

var _is_fishing: bool = false
var _rng := RandomNumberGenerator.new()

@onready var bobber: ColorRect = $Bobber


func _ready() -> void:
	super._ready()
	_rng.randomize()
	if bobber != null:
		bobber.visible = false


func can_interact(interactor: Node) -> bool:
	if _is_fishing or not super.can_interact(interactor):
		return false
	var msg_box := _get_message_box()
	if msg_box != null and msg_box.is_open():
		return false
	var mini := _get_minigame()
	if mini != null and mini.is_open():
		return false
	return true


func _on_interact(interactor: Node) -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var selected_id: String = str(inv.get_selected_hotbar_item().get("item_id", "")) if inv != null else ""
	if inv == null or not inv.has_item("fishing_rod", 1):
		var msg := _get_message_box()
		if msg != null:
			msg.show_message("Memancing", "Kamu membutuhkan Pancingan untuk memancing di sini.")
		return
	if selected_id != "fishing_rod":
		var msg := _get_message_box()
		if msg != null:
			msg.show_message("Memancing", "Pilih Pancingan di Hotbar terlebih dahulu sebelum memancing!")
		return

	_start_fishing(interactor)


func _start_fishing(interactor: Node) -> void:
	_is_fishing = true
	var cast_dir: Vector2 = _face_toward_water(interactor)

	if interactor != null and interactor.has_method("start_continuous_action"):
		interactor.start_continuous_action("fish")
	elif interactor != null:
		interactor.set_physics_process(false)

	if bobber != null and interactor is Node2D:
		var p_pos: Vector2 = (interactor as Node2D).global_position
		var dist_cast: float = 30.0 if cast_dir == Vector2.UP else 22.0
		var target_pos: Vector2 = p_pos + cast_dir * dist_cast
		target_pos.x = clampf(target_pos.x, water_rect.position.x + 2.0, water_rect.end.x - 2.0)
		target_pos.y = clampf(target_pos.y, water_rect.position.y + 2.0, water_rect.end.y - 4.0)
		bobber.z_index = -1
		bobber.global_position = target_pos - Vector2(2.0, 2.0)
		bobber.visible = true

	var mini := _get_minigame()
	if mini != null:
		mini.show_waiting()

	await get_tree().create_timer(1.1).timeout

	var success: bool = false
	if mini != null:
		mini.start_minigame()
		success = await mini.finished
	else:
		success = true

	if bobber != null:
		bobber.visible = false

	if is_instance_valid(interactor):
		if interactor.has_method("stop_action"):
			interactor.stop_action()
		else:
			interactor.set_physics_process(true)

	_is_fishing = false

	var msg := _get_message_box()
	if not success:
		var am_fail: Node = get_node_or_null("/root/AudioManager")
		if am_fail != null:
			am_fail.play_sfx("ui")
		if msg != null:
			msg.show_message("Memancing Gagal", "Ikannya lepas! Arahkan bar tepat ke kotak hijau.")
		return

	var caught_id: String = roll_catch()
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		var leftover: int = inv.add_item(caught_id, 1)
		var item_data = inv.get_item_data(caught_id)
		var fish_name: String = item_data.item_name if item_data != null else caught_id
		var sell_val: int = item_data.sell_price if item_data != null else 0

		if is_instance_valid(interactor) and interactor.has_method("play_action"):
			interactor.play_action("catch")
		if item_data != null:
			_spawn_catch_popup(interactor, item_data.icon_index)

		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null:
			am.play_sfx("catch")

		if leftover == 0:
			fish_caught.emit(caught_id)
			if msg != null:
				msg.show_message("Hasil Tangkapan", "Kamu mendapatkan %s! (Nilai jual: %d G)" % [fish_name, sell_val])
		elif msg != null:
			msg.show_message("Tas Penuh", "Kamu menangkap %s, tetapi tasmu penuh!" % fish_name)


func _face_toward_water(interactor: Node) -> Vector2:
	if not (interactor is Node2D):
		return Vector2.RIGHT
	var p_pos: Vector2 = (interactor as Node2D).global_position
	var closest := Vector2(
		clampf(p_pos.x, water_rect.position.x, water_rect.end.x),
		clampf(p_pos.y, water_rect.position.y, water_rect.end.y)
	)
	var diff: Vector2 = closest - p_pos
	if diff.length() < 0.5:
		diff = global_position - p_pos
	var dir: Vector2
	if absf(diff.x) >= absf(diff.y):
		dir = Vector2.RIGHT if diff.x >= 0.0 else Vector2.LEFT
	else:
		dir = Vector2.DOWN if diff.y >= 0.0 else Vector2.UP
	if "facing_direction" in interactor:
		interactor.facing_direction = dir
	return dir


func roll_catch() -> String:
	var r: float = _rng.randf()
	if r < 0.50:
		return "fish_nila"
	if r < 0.85:
		return "fish_lele"
	return "fish_mas"


func _spawn_catch_popup(interactor: Node, icon_index: int) -> void:
	if not ResourceLoader.exists(ITEMS_TEX_PATH) or not (interactor is Node2D):
		return
	var tex: Texture2D = load(ITEMS_TEX_PATH) as Texture2D
	if tex == null:
		return

	var fish_sprite := Sprite2D.new()
	fish_sprite.texture = tex
	fish_sprite.region_enabled = true
	fish_sprite.region_rect = Rect2(icon_index * 16, 0, 16, 16)
	fish_sprite.z_index = 25
	fish_sprite.global_position = (interactor as Node2D).global_position + Vector2(0, -18)
	get_tree().current_scene.add_child(fish_sprite)

	var tween: Tween = create_tween()
	tween.tween_property(fish_sprite, "global_position:y", fish_sprite.global_position.y - 16.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.35)
	tween.tween_property(fish_sprite, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(fish_sprite.queue_free)


func _get_minigame() -> FishingMinigameScript:
	var node: Node = get_tree().get_first_node_in_group("fishing_minigame")
	if node is FishingMinigameScript:
		return node as FishingMinigameScript
	return null


func _get_message_box() -> MessageBoxScript:
	var node: Node = get_tree().get_first_node_in_group("message_box")
	if node is MessageBoxScript:
		return node as MessageBoxScript
	return null
