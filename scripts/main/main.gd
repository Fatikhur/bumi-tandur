extends Node2D
## Root scene coordinator for Bumi Tandur (world switching, UI locks, HUD bindings).

const Player := preload("res://scripts/player/player.gd")
const InteractionPrompt := preload("res://scripts/ui/interaction_prompt.gd")
const MessageBox := preload("res://scripts/ui/message_box.gd")
const FarmingHUD := preload("res://scripts/ui/farming_hud.gd")
const InventoryUI := preload("res://scripts/ui/inventory_ui.gd")
const StorageUI := preload("res://scripts/ui/storage_ui.gd")

@onready var world_container: Node2D = $WorldContainer
@onready var player: Player = $Player
@onready var interaction_prompt: InteractionPrompt = $InteractionPrompt
@onready var message_box: MessageBox = $MessageBox
@onready var farming_hud: FarmingHUD = $FarmingHUD
@onready var inventory_ui: InventoryUI = $InventoryUI
@onready var storage_ui: StorageUI = $StorageUI
@onready var fade_rect: ColorRect = $TransitionLayer/FadeRect

var _is_transitioning: bool = false


func _ready() -> void:
	add_to_group("world_host")
	if player != null and interaction_prompt != null:
		interaction_prompt.bind_interactor(player.get_interactor())
	if player != null and farming_hud != null:
		farming_hud.bind_farming(player.get_farming())
	if message_box != null:
		message_box.opened.connect(_update_player_lock)
		message_box.closed.connect(_update_player_lock)
	if inventory_ui != null:
		inventory_ui.bag_opened.connect(_update_player_lock)
		inventory_ui.bag_closed.connect(_update_player_lock)
	if storage_ui != null:
		storage_ui.opened.connect(_update_player_lock)
		storage_ui.closed.connect(_update_player_lock)


func change_world(scene_path: String, spawn_name: String = "PlayerSpawn") -> void:
	if _is_transitioning or scene_path.is_empty():
		return
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return

	_is_transitioning = true
	_update_player_lock()

	var tween_out: Tween = create_tween()
	tween_out.tween_property(fade_rect, "color:a", 1.0, 0.15)
	await tween_out.finished

	for child in world_container.get_children():
		child.queue_free()

	var new_world: Node = packed.instantiate()
	world_container.add_child(new_world)

	var spawn_node: Node = new_world.get_node_or_null(spawn_name)
	if spawn_node is Node2D and player != null:
		player.global_position = (spawn_node as Node2D).global_position

	var tween_in: Tween = create_tween()
	tween_in.tween_property(fade_rect, "color:a", 0.0, 0.15)
	await tween_in.finished

	_is_transitioning = false
	_update_player_lock()


func _update_player_lock() -> void:
	if player == null:
		return
	var locked: bool = _is_transitioning
	if message_box != null and message_box.is_open():
		locked = true
	if inventory_ui != null and inventory_ui.is_bag_open():
		locked = true
	if storage_ui != null and storage_ui.is_open():
		locked = true
	player.set_physics_process(not locked)
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.is_paused = locked
