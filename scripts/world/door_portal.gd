class_name DoorPortal
extends "res://scripts/core/interactable.gd"
## Transitions between world scenes on interact or automatically when walked into.

@export_file("*.tscn") var target_scene_path: String = ""
@export var target_spawn_name: String = "PlayerSpawn"
@export var auto_trigger: bool = false


func _ready() -> void:
	super._ready()
	if auto_trigger:
		collision_layer = 0
		collision_mask = 1
		monitoring = true
		monitorable = false
		body_entered.connect(_on_body_entered)


func can_interact(interactor: Node) -> bool:
	if auto_trigger:
		return false
	return super.can_interact(interactor)


func _on_interact(_interactor: Node) -> void:
	_trigger_transition()


func _on_body_entered(body: Node2D) -> void:
	if auto_trigger and body is CharacterBody2D and body.name == "Player":
		_trigger_transition()


func _trigger_transition() -> void:
	if target_scene_path.is_empty():
		return
	var host: Node = get_tree().get_first_node_in_group("world_host")
	if host != null and host.has_method("change_world"):
		host.change_world(target_scene_path, target_spawn_name)
