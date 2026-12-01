class_name Interactable
extends Area2D
## Reusable base class for any object the player can interact with
## (signposts, NPCs, shipping bins, doors, fishing spots, etc.).

signal interacted(interactor: Node)

@export var prompt_text: String = "Interact"
@export var is_enabled: bool = true


func _ready() -> void:
	# Dedicated layer 2 (bit 2) for interactable detection.
	collision_layer = 2
	collision_mask = 0
	monitoring = false
	monitorable = true


func can_interact(_interactor: Node) -> bool:
	return is_enabled


func get_prompt_text() -> String:
	return prompt_text


func interact(interactor: Node) -> void:
	if not can_interact(interactor):
		return
	interacted.emit(interactor)
	_on_interact(interactor)


## Override in subclasses for custom interaction behavior.
func _on_interact(_interactor: Node) -> void:
	pass
