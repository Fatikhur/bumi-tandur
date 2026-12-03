class_name TrainingDummy
extends StaticBody2D
## Practice dummy for the Guild Training Field; reacts to player sword hits with wobble & reset.

const HealthComponentScript := preload("res://scripts/combat/health_component.gd")
const HurtboxScript := preload("res://scripts/combat/hurtbox.gd")

@onready var sprite: Sprite2D = $Sprite2D
@onready var health: HealthComponentScript = $HealthComponent
@onready var hurtbox: HurtboxScript = $Hurtbox


func _ready() -> void:
	if hurtbox != null:
		hurtbox.hit_received.connect(_on_hit_received)
	if health != null:
		health.died.connect(func() -> void: health.reset_full())


func _on_hit_received(_dmg: int, knockback_dir: Vector2, _kb: float, _attacker: Node) -> void:
	if sprite == null:
		return
	var offset_x: float = 4.0 if knockback_dir.x >= 0.0 else -4.0
	var tw := create_tween()
	tw.tween_property(sprite, "position:x", offset_x, 0.06)
	tw.parallel().tween_property(sprite, "modulate", Color(1.0, 0.72, 0.56, 1.0), 0.06)
	tw.tween_property(sprite, "position:x", 0.0, 0.12)
	tw.parallel().tween_property(sprite, "modulate", Color(1, 1, 1, 1), 0.12)
