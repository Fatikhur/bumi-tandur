extends Node2D
## Dedicated Market District (Distrik Pasar) east of Residential Village and south of Guild District.

const WorldAutoTiler := preload("res://scripts/world/world_autotiler.gd")
const ForestBorder := preload("res://scripts/world/forest_border.gd")
const AreaGateScript := preload("res://scripts/world/area_gate.gd")

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer
@onready var season_modulate: CanvasModulate = $SeasonModulate


func _ready() -> void:
	_build_tiles()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	ForestBorder.apply(self, ground_layer, boundary_layer)
	_setup_area_gates()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(func(_s: String) -> void: _apply_season_tint())
		_apply_season_tint()


func _setup_area_gates() -> void:
	_add_gate("ResidentialGate", Vector2(20, 160), "res://assets/environment/shared/gates/residential_gate.png", false, true)
	_add_gate("GuildGate", Vector2(224, 14), "res://assets/environment/shared/gates/guild_gate_h.png", true, false)


func _add_gate(gate_name: String, pos: Vector2, tex_path: String, horiz: bool, flipped: bool) -> void:
	if get_node_or_null(gate_name) != null:
		return
	var gate := AreaGateScript.new()
	gate.name = gate_name
	gate.position = pos
	gate.is_horizontal = horiz
	gate.flip_h = flipped
	gate.show_floating_label = false
	if ResourceLoader.exists(tex_path):
		gate.gate_texture = load(tex_path) as Texture2D
	add_child(gate)


func _build_tiles() -> void:
	var w: int = 28
	var h: int = 18

	for y in range(h):
		for x in range(w):
			var is_flower: bool = ((x * 5 + y * 7) % 11 == 0)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 0) if is_flower else Vector2i(0, 0))

	# West entrance from Residential (x=0..4, varied y=8..10)
	for x in range(0, 5):
		ground_layer.set_cell(Vector2i(x, 9), 0, Vector2i(2, 0))
		if x <= 2 or x == 4:
			ground_layer.set_cell(Vector2i(x, 10), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(3, 8), 0, Vector2i(2, 0))

	# North avenue to Guild District (x=13..14, y=0..6) with organic curve
	for y in range(0, 7):
		ground_layer.set_cell(Vector2i(13, y), 0, Vector2i(2, 0))
		if y != 3:
			ground_layer.set_cell(Vector2i(14, y), 0, Vector2i(2, 0))
	ground_layer.set_cell(Vector2i(12, 2), 0, Vector2i(2, 0))

	# Central Market Stone Promenade (x=4..23, y=6..12)
	for y in range(6, 13):
		for x in range(4, 24):
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(3, 1))

	# Varied cream dirt pads under the 3 market stalls (x=5..22, y=13..14)
	for y in range(13, 15):
		for x in range(5, 23):
			if (x == 11 or x == 17) and y == 14:
				continue
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 0))

	# Detached cream wear patches in upper & lower market corners
	for p in [Vector2i(7, 4), Vector2i(9, 3), Vector2i(19, 4), Vector2i(21, 3), Vector2i(25, 10)]:
		ground_layer.set_cell(p, 0, Vector2i(2, 0))

	# Perimeter boundaries (leave W gate x=0, y=9..10 and N gate x=13..14, y=0 open)
	for x in range(w):
		if x != 13 and x != 14:
			boundary_layer.set_cell(Vector2i(x, 0), 0, Vector2i(2, 1))
		boundary_layer.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))
	for y in range(1, h - 1):
		if y != 9 and y != 10:
			boundary_layer.set_cell(Vector2i(0, y), 0, Vector2i(1, 1))
		boundary_layer.set_cell(Vector2i(w - 1, y), 0, Vector2i(2, 1))


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
