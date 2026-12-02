class_name Hitbox
extends Area2D
## Reusable Hitbox Area2D that damages opposing Hurtbox areas once per swing.

const HurtboxScript := preload("res://scripts/combat/hurtbox.gd")

signal hit_landed(target: Node, damage: int)

@export var team: String = "player"
@export var damage: int = 20
@export var knockback_force: float = 90.0

var _hit_targets: Array[Node] = []


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4
	monitoring = false
	area_entered.connect(_on_area_entered)


func reset_swing() -> void:
	_hit_targets.clear()


func activate_swing() -> void:
	reset_swing()
	monitoring = true
	# Also check already-overlapping hurtboxes immediately
	for area in get_overlapping_areas():
		_try_hit(area)


func deactivate_swing() -> void:
	monitoring = false


func _on_area_entered(area: Area2D) -> void:
	if monitoring:
		_try_hit(area)


func _try_hit(area: Area2D) -> void:
	if not (area is HurtboxScript):
		return
	var hb := area as HurtboxScript
	if hb.team == team or _hit_targets.has(hb):
		return
	_hit_targets.append(hb)
	var dir: Vector2 = (hb.global_position - global_position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.DOWN
	if hb.receive_hit(damage, dir, knockback_force, get_parent()):
		hit_landed.emit(hb.get_parent(), damage)
