class_name Monster
extends CharacterBody2D
## Reusable data-driven Monster controller with Idle/Chase/Attack AI, Health, Hurtbox, Hitbox, and LootDrop.

const MonsterDataScript := preload("res://scripts/monster/monster_data.gd")
const HealthComponentScript := preload("res://scripts/combat/health_component.gd")
const HurtboxScript := preload("res://scripts/combat/hurtbox.gd")
const HitboxScript := preload("res://scripts/combat/hitbox.gd")
const LootDropScene := preload("res://scenes/monster/loot_drop.tscn")
const MONSTER_TEX_PATH: String = "res://assets/characters/monsters_placeholder.png"

signal monster_defeated(monster_id: String)

@export var monster_data: Resource

@onready var sprite: Sprite2D = $Sprite2D
@onready var health: HealthComponentScript = $HealthComponent
@onready var hurtbox: HurtboxScript = $Hurtbox
@onready var attack_hitbox: HitboxScript = $AttackHitbox
@onready var hp_bg: ColorRect = $HPBarBG
@onready var hp_fill: ColorRect = $HPBarBG/HPBarFill

var _home_pos: Vector2 = Vector2.ZERO
var _anim_timer: float = 0.0
var _anim_frame: int = 0
var _attack_timer: float = 0.0
var _swing_timer: float = 0.0
var _knockback_vel: Vector2 = Vector2.ZERO
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("monster")
	_rng.randomize()
	_home_pos = global_position
	_apply_monster_data()

	if health != null:
		health.health_changed.connect(_on_health_changed)
		health.died.connect(_on_died)
	if hurtbox != null:
		hurtbox.hit_received.connect(_on_hit_received)
	if hp_bg != null:
		hp_bg.visible = false


func _apply_monster_data() -> void:
	if not (monster_data is MonsterDataScript):
		return
	var d := monster_data as MonsterDataScript
	if health != null:
		health.max_hp = d.max_hp
		health.reset_full()
	if attack_hitbox != null:
		attack_hitbox.damage = d.attack_damage
	if sprite != null and ResourceLoader.exists(MONSTER_TEX_PATH):
		sprite.texture = load(MONSTER_TEX_PATH) as Texture2D
		sprite.region_enabled = true
		sprite.modulate = d.tint_color
		_update_sprite_frame()


func _update_sprite_frame() -> void:
	if sprite == null or not (monster_data is MonsterDataScript):
		return
	var d := monster_data as MonsterDataScript
	sprite.region_rect = Rect2(_anim_frame * 16, d.sprite_row * 16, 16, 16)


func _physics_process(delta: float) -> void:
	if health != null and health.current_hp <= 0:
		return

	_anim_timer += delta
	if _anim_timer >= 0.30:
		_anim_timer = 0.0
		_anim_frame = 1 - _anim_frame
		_update_sprite_frame()

	if _attack_timer > 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
	if _swing_timer > 0.0:
		_swing_timer = maxf(0.0, _swing_timer - delta)
		if _swing_timer == 0.0 and attack_hitbox != null:
			attack_hitbox.deactivate_swing()

	if _knockback_vel.length() > 4.0:
		velocity = _knockback_vel
		move_and_slide()
		_knockback_vel = _knockback_vel.lerp(Vector2.ZERO, minf(1.0, delta * 10.0))
		return

	if not (monster_data is MonsterDataScript):
		return
	var d := monster_data as MonsterDataScript
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and player.is_physics_processing():
		var to_player: Vector2 = player.global_position - global_position
		var dist: float = to_player.length()
		if dist <= d.attack_range:
			velocity = Vector2.ZERO
			if _attack_timer <= 0.0:
				_perform_attack(to_player.normalized(), d)
		elif dist <= d.detection_range:
			velocity = to_player.normalized() * d.move_speed
			move_and_slide()
			if sprite != null and absf(velocity.x) > 1.0:
				sprite.flip_h = velocity.x < 0.0
			return

	# Return gently toward home if idle
	var to_home: Vector2 = _home_pos - global_position
	if to_home.length() > 8.0:
		velocity = to_home.normalized() * (d.move_speed * 0.6)
		move_and_slide()
	else:
		velocity = Vector2.ZERO


func _perform_attack(dir: Vector2, d: MonsterDataScript) -> void:
	_attack_timer = d.attack_cooldown
	if attack_hitbox != null:
		attack_hitbox.damage = d.attack_damage
		attack_hitbox.position = (dir if dir != Vector2.ZERO else Vector2.DOWN) * 10.0
		attack_hitbox.activate_swing()
	_swing_timer = 0.16


func _on_hit_received(_dmg: int, knockback_dir: Vector2, knockback_force: float, _attacker: Node) -> void:
	_knockback_vel = knockback_dir * knockback_force
	if sprite != null:
		var tw := create_tween()
		tw.tween_property(sprite, "modulate", Color(1.0, 0.35, 0.35, 1.0), 0.08)
		var base_col: Color = (monster_data as MonsterDataScript).tint_color if monster_data is MonsterDataScript else Color.WHITE
		tw.tween_property(sprite, "modulate", base_col, 0.12)


func _on_health_changed(current: int, max_val: int) -> void:
	if hp_bg != null and hp_fill != null:
		hp_bg.visible = current < max_val and current > 0
		var ratio: float = clampf(float(current) / maxf(1.0, float(max_val)), 0.0, 1.0)
		hp_fill.size.x = 16.0 * ratio


func _on_died() -> void:
	var m_id: String = ""
	if monster_data is MonsterDataScript:
		var d := monster_data as MonsterDataScript
		m_id = d.monster_id
		if not d.loot_item_id.is_empty() and _rng.randf() <= d.loot_chance and get_parent() != null:
			var drop := LootDropScene.instantiate()
			drop.global_position = global_position
			drop.setup(d.loot_item_id, 1)
			get_parent().call_deferred("add_child", drop)

	if not m_id.is_empty():
		monster_defeated.emit(m_id)
		var qm: Node = get_node_or_null("/root/QuestManager")
		if qm != null and qm.has_method("report_progress"):
			qm.report_progress(3, m_id, 1) # QuestData.QuestType.DEFEAT

	queue_free()
