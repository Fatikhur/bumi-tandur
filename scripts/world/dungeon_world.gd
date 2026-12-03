extends Node2D
## 3-Room Modular Cave & Dungeon (Entrance Hall, Crystal Cavern, Treasure Chamber).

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
	var w: int = 36
	var h: int = 24

	for y in range(h):
		for x in range(w):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# Main stone-dirt corridor connecting Entrance -> Crystal Cavern -> Treasure Chamber
	for x in range(0, 33):
		ground_layer.set_cell(Vector2i(x, 11), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(x, 12), 0, Vector2i(2, 0))

	# Outer perimeter (leave west entrance x=0, y=11..12 open)
	for x in range(w):
		boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(2, 1))
	for y in range(1, h - 1):
		if y != 11 and y != 12:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))

	# Room 1 top/bottom framing walls (x=1..9, y=1..5 and y=18..22)
	for x in range(1, 10):
		boundary_layer.set_cell(Vector2i(x, 5), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, 18), 0, Vector2i(2, 1))

	# Wall between Room 1 (Entrance) and Room 2 (Crystal Cavern) at x=10, doorway y=11..12
	for y in range(1, h - 1):
		if y != 11 and y != 12:
			boundary_layer.set_cell(Vector2i(10, y), 0, Vector2i(2, 1))

	# Wall between Room 2 (Crystal Cavern) and Room 3 (Treasure Chamber) at x=24, doorway y=11..12
	for y in range(1, h - 1):
		if y != 11 and y != 12:
			boundary_layer.set_cell(Vector2i(24, y), 0, Vector2i(2, 1))

	# Room 3 top/bottom framing walls (x=25..34, y=3 and y=20)
	for x in range(25, 35):
		boundary_layer.set_cell(Vector2i(x, 3), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, 20), 0, Vector2i(2, 1))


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
