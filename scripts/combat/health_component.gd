class_name HealthComponent
extends Node
## Reusable HP component for Player and Monsters.

signal health_changed(current: int, max_hp: int)
signal damaged(amount: int, source: Node)
signal healed(amount: int)
signal died

@export var max_hp: int = 100
var current_hp: int = 100


func _ready() -> void:
	current_hp = maxi(1, max_hp)
	health_changed.emit(current_hp, max_hp)


func take_damage(amount: int, source: Node = null) -> bool:
	if amount <= 0 or current_hp <= 0:
		return false
	current_hp = maxi(0, current_hp - amount)
	damaged.emit(amount, source)
	health_changed.emit(current_hp, max_hp)
	if current_hp == 0:
		died.emit()
	return true


func heal(amount: int) -> void:
	if amount <= 0 or current_hp <= 0:
		return
	var prev: int = current_hp
	current_hp = mini(max_hp, current_hp + amount)
	if current_hp > prev:
		healed.emit(current_hp - prev)
		health_changed.emit(current_hp, max_hp)


func reset_full() -> void:
	current_hp = max_hp
	health_changed.emit(current_hp, max_hp)
