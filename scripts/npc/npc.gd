class_name NPC
extends CharacterBody2D
## Reusable data-driven NPC controller with time-based schedule, cozy wandering, and dialogue.

const NPCDataScript := preload("res://scripts/npc/npc_data.gd")
const MessageBoxScript := preload("res://scripts/ui/message_box.gd")
const ShopUIScript := preload("res://scripts/ui/shop_ui.gd")
const NPC_TEX_PATH: String = "res://assets/characters/npcs_placeholder.png"
const WALK_ANIM_FPS: float = 7.0
const WALK_FRAME_COUNT: int = 4

signal npc_talked(npc_data: Resource)

@export var npc_data: Resource
@export var move_speed: float = 26.0
@export var wander_radius: float = 32.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var interactable: Area2D = $Interactable

var _schedule_anchor: Vector2 = Vector2.ZERO
var _target_position: Vector2 = Vector2.ZERO
var _has_target: bool = false
var _facing_col: int = 0 # 0: down, 1: up, 2: left, 3: right
var _walk_frame: int = 0
var _walk_anim_time: float = 0.0
var _wander_timer: float = 1.5
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("npc")
	_rng.randomize()
	_schedule_anchor = global_position
	_target_position = global_position
	_setup_visual()
	_setup_interactable()

	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.time_changed.connect(_on_time_changed)
		tm.day_started.connect(_on_day_started)
		_update_schedule(tm.current_hour, true)


func _setup_visual() -> void:
	if sprite == null or not ResourceLoader.exists(NPC_TEX_PATH):
		return
	sprite.texture = load(NPC_TEX_PATH) as Texture2D
	sprite.region_enabled = true
	_apply_sprite_frame()


func _setup_interactable() -> void:
	if interactable == null or not (npc_data is NPCDataScript):
		return
	var data := npc_data as NPCDataScript
	if "prompt_text" in interactable:
		interactable.prompt_text = ("Buka Toko (%s)" if data.is_merchant else "Bicara (%s)") % data.npc_name


func _physics_process(delta: float) -> void:
	var msg_box := get_tree().get_first_node_in_group("message_box")
	if msg_box is MessageBoxScript and (msg_box as MessageBoxScript).is_open():
		velocity = Vector2.ZERO
		_reset_to_idle()
		return
	var shop_ui := get_tree().get_first_node_in_group("shop_ui")
	if shop_ui is ShopUIScript and (shop_ui as ShopUIScript).is_open():
		velocity = Vector2.ZERO
		_reset_to_idle()
		return

	if _has_target:
		var to_target: Vector2 = _target_position - global_position
		if to_target.length() <= 2.0:
			velocity = Vector2.ZERO
			_has_target = false
			_facing_col = 0
			_reset_to_idle()
			_wander_timer = _rng.randf_range(1.8, 4.0)
			return

		var prev_pos: Vector2 = global_position
		var dir: Vector2 = to_target.normalized()
		velocity = dir * move_speed
		move_and_slide()
		_face_direction(dir)
		_walk_anim_time += delta * WALK_ANIM_FPS
		var next_frame: int = int(_walk_anim_time) % WALK_FRAME_COUNT
		if next_frame != _walk_frame:
			_walk_frame = next_frame
			_apply_sprite_frame()

		# If blocked by wall/player, pick a new spot shortly.
		if global_position.distance_to(prev_pos) < 0.05:
			_has_target = false
			_reset_to_idle()
			_wander_timer = 1.2
	else:
		_wander_timer -= delta
		if _wander_timer <= 0.0 and wander_radius > 0.0:
			_pick_wander_target()


func _pick_wander_target() -> void:
	var angle: float = _rng.randf_range(0.0, TAU)
	var dist: float = _rng.randf_range(10.0, wander_radius)
	_target_position = _schedule_anchor + Vector2(cos(angle), sin(angle)) * dist
	_has_target = true


func talk_to(interactor: Node) -> void:
	if not (npc_data is NPCDataScript):
		return
	var data := npc_data as NPCDataScript

	_has_target = false
	velocity = Vector2.ZERO
	if interactor is Node2D:
		_face_direction((interactor as Node2D).global_position - global_position)

	if data.is_merchant:
		var shop_ui := get_tree().get_first_node_in_group("shop_ui")
		if shop_ui is ShopUIScript:
			(shop_ui as ShopUIScript).open(data.npc_name, data.shop_categories)
			npc_talked.emit(data)
			return

	var lines: Array[String] = _get_dialogue_for_current_time(data).duplicate()
	if data.npc_id == "kapten_arya":
		var qm: Node = get_node_or_null("/root/QuestManager")
		if qm != null and qm.has_method("has_claimable_quests") and qm.has_claimable_quests():
			lines.insert(0, "Kerja bagus, petualang! Ada hadiah quest yang sudah siap kamu klaim di Papan Quest [Q].")
	var msg_box := get_tree().get_first_node_in_group("message_box")
	if msg_box is MessageBoxScript:
		var speaker: String = "%s (%s)" % [data.npc_name, data.role]
		(msg_box as MessageBoxScript).show_dialogue(speaker, lines)

	npc_talked.emit(data)


func _get_dialogue_for_current_time(data: NPCDataScript) -> Array[String]:
	var hour: int = 8
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		hour = tm.current_hour

	if hour < 12 and not data.dialogues_morning.is_empty():
		return data.dialogues_morning
	if hour < 17 and not data.dialogues_afternoon.is_empty():
		return data.dialogues_afternoon
	if not data.dialogues_evening.is_empty():
		return data.dialogues_evening
	if not data.dialogues_morning.is_empty():
		return data.dialogues_morning
	return ["Halo!"]


func _on_time_changed(hour: int, _minute: int) -> void:
	_update_schedule(hour, false)


func _on_day_started(_day: int, _season_id: String, _year: int) -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	var hour: int = tm.current_hour if tm != null else 6
	_update_schedule(hour, true)


func _update_schedule(hour: int, snap_immediately: bool) -> void:
	if not (npc_data is NPCDataScript):
		return
	var data := npc_data as NPCDataScript
	if data.schedule.is_empty():
		return

	var chosen_pos: Vector2 = global_position
	var best_hour: int = -1
	for entry in data.schedule:
		var entry_hour: int = int(entry.get("hour", 0))
		if entry_hour <= hour and entry_hour >= best_hour:
			best_hour = entry_hour
			chosen_pos = entry.get("position", global_position)

	if best_hour >= 0:
		_schedule_anchor = chosen_pos
		_target_position = chosen_pos
		_has_target = not snap_immediately
		if snap_immediately:
			global_position = chosen_pos


func _face_direction(dir: Vector2) -> void:
	if absf(dir.x) >= absf(dir.y):
		_facing_col = 3 if dir.x > 0.0 else 2
	else:
		_facing_col = 0 if dir.y > 0.0 else 1
	_apply_sprite_frame()


func _reset_to_idle() -> void:
	_walk_anim_time = 0.0
	if _walk_frame != 0:
		_walk_frame = 0
	if sprite != null:
		sprite.position.y = -12.0
	_apply_sprite_frame()


func _apply_sprite_frame() -> void:
	if sprite == null or not sprite.region_enabled:
		return
	var row: int = 0
	if npc_data is NPCDataScript:
		row = (npc_data as NPCDataScript).sprite_row
	sprite.region_rect = Rect2(_walk_frame * 64, (row * 4 + _facing_col) * 64, 64, 64)
