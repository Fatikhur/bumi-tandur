extends Node2D
## Coordinates world-level visual atmosphere and east village gate opening.

@onready var season_modulate: CanvasModulate = $SeasonModulate
@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var boundary_layer: TileMapLayer = $BoundaryLayer


func _ready() -> void:
	_open_village_gate()
	WorldAutoTiler.apply(ground_layer, boundary_layer)
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.season_changed.connect(_on_season_changed)
		_apply_season_tint()


func _open_village_gate() -> void:
	if boundary_layer != null:
		boundary_layer.erase_cell(Vector2i(27, 10))
		boundary_layer.erase_cell(Vector2i(27, 11))
	if ground_layer != null:
		ground_layer.set_cell(Vector2i(26, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(26, 11), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(27, 10), 0, Vector2i(2, 0))
		ground_layer.set_cell(Vector2i(27, 11), 0, Vector2i(2, 0))


func _on_season_changed(_season_id: String) -> void:
	_apply_season_tint()


func _apply_season_tint() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm == null or season_modulate == null:
		return
	var s_data = tm.get_current_season_data()
	if s_data != null:
		season_modulate.color = s_data.ambient_tint
