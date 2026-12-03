class_name PlayerCombat
extends Node2D
## Handles player sword attacks (4-directional arc + hitbox), damage intake, knockback, and defeat.

const PlayerScript := preload("res://scripts/player/player.gd")
const ItemDataScript := preload("res://scripts/inventory/item_data.gd")
const HealthComponentScript := preload("res://scripts/combat/health_component.gd")
const HitboxScript := preload("res://scripts/combat/hitbox.gd")
const HurtboxScript := preload("res://scripts/combat/hurtbox.gd")

signal player_defeated

@export var attack_cooldown: float = 0.32
@export var swing_duration: float = 0.16

@onready var health: HealthComponentScript = $HealthComponent
@onready var sword_hitbox: HitboxScript = $SwordHitbox
@onready var hurtbox: HurtboxScript = $PlayerHurtbox
@onready var slash_arc: Polygon2D = $SwordHitbox/SlashArc

var _player: PlayerScript
var _cooldown_timer: float = 0.0
var _swing_timer: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO


func _ready() -> void:
	_player = get_parent() as PlayerScript
	if slash_arc != null:
		slash_arc.visible = false
	if hurtbox != null:
		hurtbox.hit_received.connect(_on_hit_received)
	if health != null:
		health.died.connect(_on_player_died)
	if sword_hitbox != null:
		sword_hitbox.hit_landed.connect(_on_sword_hit_landed)


func _process(delta: float) -> void:
	if _cooldown_timer > 0.0:
		_cooldown_timer = maxf(0.0, _cooldown_timer - delta)
	if _swing_timer > 0.0:
		_swing_timer = maxf(0.0, _swing_timer - delta)
		if _swing_timer == 0.0:
			if is_instance_valid(sword_hitbox):
				sword_hitbox.deactivate_swing()
			if is_instance_valid(slash_arc):
				slash_arc.visible = false
	if _knockback_vel.length() > 2.0 and _player != null:
		_player.global_position += _knockback_vel * delta
		_knockback_vel = _knockback_vel.lerp(Vector2.ZERO, minf(1.0, delta * 12.0))


func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not _player.is_physics_processing():
		return
	if event.is_action_pressed("attack"):
		if try_attack():
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("use_tool") and _is_weapon_selected():
		if try_attack():
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("use_tool") and _try_use_consumable():
		get_viewport().set_input_as_handled()


func _is_weapon_selected() -> bool:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return false
	var slot: Dictionary = inv.get_selected_hotbar_item()
	var item_id: String = str(slot.get("item_id", ""))
	if item_id.is_empty():
		return false
	var data = inv.get_item_data(item_id)
	return data != null and int(data.category) == ItemDataScript.Category.WEAPON


func _get_equipped_weapon_damage() -> int:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return 0
	var slot: Dictionary = inv.get_selected_hotbar_item()
	var item_id: String = str(slot.get("item_id", ""))
	var data = inv.get_item_data(item_id)
	if data != null and int(data.category) == ItemDataScript.Category.WEAPON and data.attack_damage > 0:
		return int(data.attack_damage)
	# Fallback: check if player owns any weapon in bag when pressing [Space]
	for s in inv.slots:
		var sid: String = str(s.get("item_id", ""))
		if sid.is_empty():
			continue
		var d = inv.get_item_data(sid)
		if d != null and int(d.category) == ItemDataScript.Category.WEAPON and d.attack_damage > 0:
			return int(d.attack_damage)
	return 0


func try_attack() -> bool:
	if _player == null or _player.is_performing_action() or _cooldown_timer > 0.0:
		return false
	var dmg: int = _get_equipped_weapon_damage()
	if dmg <= 0:
		return false

	_cooldown_timer = attack_cooldown
	var dir: Vector2 = _player.facing_direction.normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.DOWN

	if sword_hitbox != null:
		sword_hitbox.damage = dmg
		sword_hitbox.position = dir * 14.0
		sword_hitbox.rotation = dir.angle()
		sword_hitbox.activate_swing()

	if slash_arc != null:
		slash_arc.visible = true
		slash_arc.modulate = Color(1, 1, 1, 0.95)

	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("hoe")

	_swing_timer = swing_duration
	return true


func _on_sword_hit_landed(target: Node, damage_val: int) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("catch")
	if target is Node2D:
		_spawn_damage_popup((target as Node2D).global_position, damage_val, Color(1.0, 0.92, 0.35, 1.0))


func _on_hit_received(damage_val: int, knockback_dir: Vector2, knockback_force: float, _attacker: Node) -> void:
	_knockback_vel = knockback_dir * knockback_force
	if _player != null:
		_spawn_damage_popup(_player.global_position, damage_val, Color(0.98, 0.32, 0.28, 1.0))
		var spr := _player.get_node_or_null("AnimatedSprite2D") as CanvasItem
		if spr != null:
			var tw := create_tween()
			tw.tween_property(spr, "modulate", Color(1.0, 0.45, 0.45, 0.65), 0.08)
			tw.tween_property(spr, "modulate", Color(1, 1, 1, 1), 0.12)


func _on_player_died() -> void:
	player_defeated.emit()


func heal_full() -> void:
	_knockback_vel = Vector2.ZERO
	if health != null:
		health.reset_full()


func _try_use_consumable() -> bool:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null or health == null:
		return false
	var slot: Dictionary = inv.get_selected_hotbar_item()
	var item_id: String = str(slot.get("item_id", ""))
	if item_id.is_empty():
		return false
	var data = inv.get_item_data(item_id)
	if data == null or int(data.category) != ItemDataScript.Category.CONSUMABLE:
		return false
	if data.heal_amount <= 0 or health.current_hp >= health.max_hp:
		return false
	if not inv.remove_item(item_id, 1):
		return false
	health.heal(int(data.heal_amount))
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("coin")
	return true


func _spawn_damage_popup(world_pos: Vector2, amount: int, col: Color) -> void:
	if get_tree().current_scene == null:
		return
	var lbl := Label.new()
	lbl.text = "-%d" % amount
	lbl.z_index = 40
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.add_theme_color_override("font_color", col)
	lbl.global_position = world_pos + Vector2(-6, -24)
	get_tree().current_scene.add_child(lbl)
	var tw := lbl.create_tween()
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y - 12.0, 0.35)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(lbl.queue_free)
