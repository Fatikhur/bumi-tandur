class_name SleepDoor
extends "res://scripts/core/interactable.gd"
## Farmhouse door interactable that advances to the next day when used.


func _on_interact(_interactor: Node) -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.advance_day()
