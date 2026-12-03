extends Node2D
## Spacious 44x28 3-Room Modular Cave & Dungeon with West exit (ScenicWorld) and South exit (GuildDistrictWorld).

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const MessageBoxScript := preload("res://scripts/ui/message_box.gd")

signal dungeon_cleared

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var monsters_node: Node2D = $Monsters

var _remaining_monsters: int = 0
var _cleared_announced: bool = false


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	_connect_monsters()


func _build_tiles() -> void:
	var w: int = 44
	var h: int = 28

	for y in range(h):
		for x in range(w):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# Main West-to-East corridor (x=0..40, y=13..14)
	for x in range(0, 41):
		ground_layer.set_cell(Vector2i(x, 13), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 14), 0, Vector2i(2, 0))

	# South branch corridor in Entrance Hall to GuildDistrictWorld (x=5..6, y=14..27)
	for y in range(14, h):
		ground_layer.set_cell(Vector2i(5, y), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(6, y), 0, Vector2i(2, 0))

	# Outer perimeter (leave West gate x=0, y=13..14 and South gate x=5..6, y=27 open)
	for x in range(w):
		boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		if x != 5 and x != 6:
			boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(2, 1))
	for y in range(1, h - 1):
		if y != 13 and y != 14:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))

	# Room 1 top framing wall (x=1..11, y=5)
	for x in range(1, 12):
		boundary_layer.set_cell(Vector2i(x, 5), 0, Vector2i(2, 1))

	# Wall between Room 1 (Entrance) and Room 2 (Crystal Cavern) at x=12, doorway y=13..14
	for y in range(1, h - 1):
		if y != 13 and y != 14:
			boundary_layer.set_cell(Vector2i(12, y), 0, Vector2i(2, 1))

	# Wall between Room 2 (Crystal Cavern) and Room 3 (Treasure Chamber) at x=29, doorway y=13..14
	for y in range(1, h - 1):
		if y != 13 and y != 14:
			boundary_layer.set_cell(Vector2i(29, y), 0, Vector2i(2, 1))

	# Room 3 top/bottom framing walls (x=30..42, y=3 and y=24)
	for x in range(30, 43):
		boundary_layer.set_cell(Vector2i(x, 3), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, 24), 0, Vector2i(2, 1))


func _connect_monsters() -> void:
	if monsters_node == null:
		return
	var sm: Node = get_node_or_null("/root/SaveManager")
	_remaining_monsters = 0
	for child in monsters_node.get_children():
		if child.has_signal("monster_defeated"):
			var m_key: String = str(child.name)
			if sm != null and sm.has_method("is_monster_defeated") and sm.is_monster_defeated(m_key):
				child.queue_free()
				continue
			_remaining_monsters += 1
			child.monster_defeated.connect(func(_mid: String) -> void: _on_monster_defeated(m_key))


func _on_monster_defeated(monster_key: String) -> void:
	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("mark_monster_defeated"):
		sm.mark_monster_defeated(monster_key)
	_remaining_monsters = maxi(0, _remaining_monsters - 1)
	if _remaining_monsters == 0 and not _cleared_announced:
		_cleared_announced = true
		dungeon_cleared.emit()
		var msg := get_tree().get_first_node_in_group("message_box")
		if msg is MessageBoxScript and not (msg as MessageBoxScript).is_open():
			(msg as MessageBoxScript).show_message("Gua Dibersihkan!", "Seluruh monster di dalam gua telah dikalahkan! Ambil harta karun di ruang timur.")
