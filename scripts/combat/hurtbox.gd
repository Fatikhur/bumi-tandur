class_name Hurtbox
extends Area2D
## Reusable Hurtbox Area2D with invulnerability frames and HealthComponent forwarding.

const HealthComponentScript := preload("res://scripts/combat/health_component.gd")

signal hit_received(damage: int, knockback_dir: Vector2, knockback_force: float, attacker: Node)

@export var team: String = "player"
@export var invulnerability_duration: float = 0.45
@export var health_component: HealthComponentScript

var _invuln_timer: float = 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0


func _process(delta: float) -> void:
	if _invuln_timer > 0.0:
		_invuln_timer = maxf(0.0, _invuln_timer - delta)


func is_invulnerable() -> bool:
	return _invuln_timer > 0.0


func receive_hit(damage: int, knockback_dir: Vector2, knockback_force: float, attacker: Node = null) -> bool:
	if is_invulnerable() or damage <= 0:
		return false
	if health_component == null or health_component.current_hp <= 0:
		return false

	_invuln_timer = invulnerability_duration
	var applied: bool = health_component.take_damage(damage, attacker)
	if applied:
		hit_received.emit(damage, knockback_dir, knockback_force, attacker)
	return applied
