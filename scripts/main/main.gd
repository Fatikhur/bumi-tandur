extends Node2D
## Root scene coordinator for Bumi Tandur (world switching, save/load, UI locks, HUD bindings).

const Player := preload("res://scripts/player/player.gd")
const InteractionPrompt := preload("res://scripts/ui/interaction_prompt.gd")
const MessageBox := preload("res://scripts/ui/message_box.gd")
const FarmingHUD := preload("res://scripts/ui/farming_hud.gd")
const InventoryUI := preload("res://scripts/ui/inventory_ui.gd")
const StorageUI := preload("res://scripts/ui/storage_ui.gd")
const ShopUI := preload("res://scripts/ui/shop_ui.gd")
const PauseMenu := preload("res://scripts/ui/pause_menu.gd")
const FishingMinigame := preload("res://scripts/ui/fishing_minigame.gd")
const WorldMapUI := preload("res://scripts/ui/world_map_ui.gd")
const MinimapUI := preload("res://scripts/ui/minimap_ui.gd")
const QuestBoardUI := preload("res://scripts/ui/quest_board_ui.gd")
const WorldRegistryScript := preload("res://scripts/world/world_registry.gd")

@onready var world_container: Node2D = $WorldContainer
@onready var player: Player = $Player
@onready var interaction_prompt: InteractionPrompt = $InteractionPrompt
@onready var message_box: MessageBox = $MessageBox
@onready var farming_hud: FarmingHUD = $FarmingHUD
@onready var inventory_ui: InventoryUI = $InventoryUI
@onready var storage_ui: StorageUI = $StorageUI
@onready var shop_ui: ShopUI = $ShopUI
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var fishing_minigame: FishingMinigame = $FishingMinigame
@onready var world_map_ui: WorldMapUI = $WorldMapUI
@onready var minimap_ui: MinimapUI = $MinimapUI
@onready var quest_board_ui: QuestBoardUI = $QuestBoardUI
@onready var fade_rect: ColorRect = $TransitionLayer/FadeRect

var _is_transitioning: bool = false
var _is_loading_save: bool = false
var _current_world_path: String = "res://scenes/world/farm_world.tscn"


func _ready() -> void:
	add_to_group("world_host")
	if fade_rect != null:
		fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	if player != null and interaction_prompt != null:
		interaction_prompt.bind_interactor(player.get_interactor())
	if player != null and farming_hud != null:
		farming_hud.bind_farming(player.get_farming())
		if player.get_combat() != null:
			farming_hud.bind_health(player.get_combat().health)
	if player != null and player.get_combat() != null:
		player.get_combat().player_defeated.connect(_on_player_defeated)
	if message_box != null:
		message_box.opened.connect(_update_player_lock)
		message_box.closed.connect(_update_player_lock)
	if inventory_ui != null:
		inventory_ui.bag_opened.connect(_update_player_lock)
		inventory_ui.bag_closed.connect(_update_player_lock)
	if storage_ui != null:
		storage_ui.opened.connect(_update_player_lock)
		storage_ui.closed.connect(_update_player_lock)
	if shop_ui != null:
		shop_ui.opened.connect(_update_player_lock)
		shop_ui.closed.connect(_update_player_lock)
	if pause_menu != null:
		pause_menu.opened.connect(_update_player_lock)
		pause_menu.closed.connect(_update_player_lock)
		pause_menu.save_requested.connect(_on_pause_save)
		pause_menu.load_requested.connect(_on_pause_load)

		var sm: Node = get_node_or_null("/root/SaveManager")
		if sm != null and "pending_load_on_start" in sm and bool(sm.pending_load_on_start):
			sm.pending_load_on_start = false
			call_deferred("_on_pause_load")
	if world_map_ui != null:
		world_map_ui.opened.connect(_update_player_lock)
		world_map_ui.closed.connect(_update_player_lock)
		world_map_ui.set_current_scene(_current_world_path)
	if quest_board_ui != null:
		quest_board_ui.opened.connect(_update_player_lock)
		quest_board_ui.closed.connect(_update_player_lock)
	if minimap_ui != null and world_container.get_child_count() > 0:
		minimap_ui.call_deferred("bind_world", world_container.get_child(0), player, _current_world_path)
	if world_container.get_child_count() > 0:
		call_deferred("_apply_camera_limits", world_container.get_child(0))
	if farming_hud != null:
		farming_hud.call_deferred("show_area_banner", WorldRegistryScript.get_display_name(_current_world_path))
	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm != null and qm.has_method("report_area_visited"):
		qm.report_area_visited(_current_world_path)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_quest") and not _is_transitioning:
		if quest_board_ui != null and not _is_any_modal_open_except_quest():
			if quest_board_ui.is_open():
				quest_board_ui.close()
			else:
				quest_board_ui.open(false)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("toggle_map") and not _is_transitioning:
		if world_map_ui != null and not _is_any_modal_open_except_map():
			if world_map_ui.is_open():
				world_map_ui.close()
			else:
				world_map_ui.open(_current_world_path)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("ui_cancel") and not _is_transitioning:
		if pause_menu != null:
			if pause_menu.is_open():
				pause_menu.close()
				get_viewport().set_input_as_handled()
			elif not _is_any_modal_open():
				pause_menu.open()
				get_viewport().set_input_as_handled()


func change_world(scene_path: String, spawn_name: String = "PlayerSpawn", override_pos: Variant = null) -> void:
	if _is_transitioning or scene_path.is_empty():
		return
	if not ResourceLoader.exists(scene_path):
		return

	_is_transitioning = true
	_update_player_lock()
	if player != null:
		player.velocity = Vector2.ZERO
		if player.has_method("stop_action"):
			player.stop_action()

	var tween_out: Tween = create_tween()
	tween_out.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_out.tween_property(fade_rect, "color:a", 1.0, 0.18)
	await tween_out.finished

	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		var tween_cancel: Tween = create_tween()
		tween_cancel.tween_property(fade_rect, "color:a", 0.0, 0.15)
		await tween_cancel.finished
		_is_transitioning = false
		_update_player_lock()
		return

	for child in world_container.get_children():
		world_container.remove_child(child)
		child.queue_free()

	var new_world: Node = packed.instantiate()
	world_container.add_child(new_world)
	if not _is_loading_save and _current_world_path == "res://scenes/world/dungeon_world.tscn" and scene_path != _current_world_path:
		var sm_exit: Node = get_node_or_null("/root/SaveManager")
		if sm_exit != null and sm_exit.has_method("reset_dungeon_encounters"):
			sm_exit.reset_dungeon_encounters()
	_current_world_path = scene_path
	if world_map_ui != null:
		world_map_ui.set_current_scene(_current_world_path)
	if minimap_ui != null:
		minimap_ui.bind_world(new_world, player, _current_world_path)
	_apply_camera_limits(new_world)
	if farming_hud != null:
		farming_hud.call_deferred("show_area_banner", WorldRegistryScript.get_display_name(_current_world_path))
	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm != null and qm.has_method("report_area_visited"):
		qm.report_area_visited(_current_world_path)

	if player != null:
		if override_pos is Vector2:
			player.global_position = override_pos as Vector2
		else:
			var spawn_node: Node = new_world.get_node_or_null(spawn_name)
			if spawn_node is Node2D:
				player.global_position = (spawn_node as Node2D).global_position
		var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
		if cam != null:
			cam.reset_smoothing()

	await get_tree().process_frame

	var tween_in: Tween = create_tween()
	tween_in.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_in.tween_property(fade_rect, "color:a", 0.0, 0.22)
	await tween_in.finished

	_is_transitioning = false
	_update_player_lock()


func _apply_camera_limits(world: Node) -> void:
	if player == null:
		return
	var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return

	if world != null and world.has_meta("camera_bounds"):
		var bounds: Rect2i = world.get_meta("camera_bounds") as Rect2i
		cam.limit_left = bounds.position.x
		cam.limit_top = bounds.position.y
		cam.limit_right = bounds.position.x + bounds.size.x
		cam.limit_bottom = bounds.position.y + bounds.size.y
	else:
		# Reset limits for small indoor rooms (HouseInterior, GuildInterior, Dungeon)
		cam.limit_left = -10000000
		cam.limit_top = -10000000
		cam.limit_right = 10000000
		cam.limit_bottom = 10000000


func _on_pause_save() -> void:
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm == null or player == null or pause_menu == null:
		return
	var hp_val: int = 100
	if player.get_combat() != null and player.get_combat().health != null:
		hp_val = player.get_combat().health.current_hp
	var ok: bool = sm.save_game(_current_world_path, player.global_position, hp_val)
	pause_menu.set_status("Progres berhasil disimpan!" if ok else "Gagal menyimpan progres.")


func _on_pause_load() -> void:
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm == null:
		return
	var result: Dictionary = sm.load_game()
	if result.is_empty():
		return
	var target_world: String = str(result.get("world_scene", "res://scenes/world/farm_world.tscn"))
	var target_pos: Vector2 = result.get("player_position", Vector2(120, 104))
	if player != null and player.get_combat() != null and player.get_combat().health != null:
		var hc = player.get_combat().health
		hc.current_hp = clampi(int(result.get("player_hp", hc.max_hp)), 1, hc.max_hp)
		hc.health_changed.emit(hc.current_hp, hc.max_hp)
	_is_loading_save = true
	await change_world(target_world, "", target_pos)
	_is_loading_save = false


func _on_player_defeated() -> void:
	if player != null and player.get_combat() != null:
		player.get_combat().heal_full()
	await change_world("res://scenes/world/house_interior.tscn", "InsideSpawn")
	if message_box != null:
		message_box.show_message("Tumbang", "HP-mu habis! Kamu diselamatkan kembali ke rumah untuk beristirahat.")


func _is_any_modal_open_except_map() -> bool:
	if quest_board_ui != null and quest_board_ui.is_open():
		return true
	return _is_any_modal_open_base()


func _is_any_modal_open_except_quest() -> bool:
	if world_map_ui != null and world_map_ui.is_open():
		return true
	return _is_any_modal_open_base()


func _is_any_modal_open_base() -> bool:
	if message_box != null and message_box.is_open():
		return true
	if inventory_ui != null and inventory_ui.is_bag_open():
		return true
	if storage_ui != null and storage_ui.is_open():
		return true
	if shop_ui != null and shop_ui.is_open():
		return true
	if fishing_minigame != null and fishing_minigame.is_open():
		return true
	if pause_menu != null and pause_menu.is_open():
		return true
	return false


func _is_any_modal_open() -> bool:
	if _is_any_modal_open_except_map():
		return true
	if world_map_ui != null and world_map_ui.is_open():
		return true
	return false


func _update_player_lock() -> void:
	if player == null:
		return
	var locked: bool = _is_transitioning or _is_any_modal_open()
	if pause_menu != null and pause_menu.is_open():
		locked = true
	player.set_physics_process(not locked)
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.is_paused = locked
