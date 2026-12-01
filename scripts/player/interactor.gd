class_name Interactor
extends Area2D
## Detects nearby Interactable areas and triggers interaction on input.

const Interactable := preload("res://scripts/core/interactable.gd")

signal target_changed(interactable: Interactable)

@export var owner_body: Node2D

var _candidates: Array[Interactable] = []
var current_target: Interactable = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _physics_process(_delta: float) -> void:
	_refresh_target()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_target != null:
		var actor: Node = owner_body if owner_body != null else get_parent()
		current_target.interact(actor)
		get_viewport().set_input_as_handled()


func _on_area_entered(area: Area2D) -> void:
	if area is Interactable and not _candidates.has(area):
		_candidates.append(area)
		_refresh_target()


func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		_candidates.erase(area)
		_refresh_target()


func _refresh_target() -> void:
	var best: Interactable = null
	var best_score: float = INF
	var actor: Node = owner_body if owner_body != null else get_parent()
	var origin: Vector2 = global_position

	for candidate in _candidates:
		if not is_instance_valid(candidate) or not candidate.can_interact(actor):
			continue
		var dist: float = origin.distance_to(candidate.global_position)
		if dist < best_score:
			best_score = dist
			best = candidate

	if best != current_target:
		current_target = best
		target_changed.emit(current_target)
