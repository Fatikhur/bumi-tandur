extends Node
## Global persistent manager for soil states, planted crops, and daily growth.
## Subscribes to TimeManager as the single source of truth for days and seasons.

const CropDataScript := preload("res://scripts/farming/crop_data.gd")

signal plot_changed(cell: Vector2i)
signal plots_refreshed
signal crop_harvested(crop_data: Resource)
signal day_advanced(day_number: int)
signal action_rejected(reason: String)

var current_day: int = 1
var plots: Dictionary = {} # Vector2i -> Dictionary
var _crop_registry: Dictionary = {} # String -> CropData


func _ready() -> void:
	_register_default_crops()
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		current_day = tm.current_day
		tm.day_started.connect(_on_day_started)


func _register_default_crops() -> void:
	var paths: Array[String] = [
		"res://data/crops/turnip.tres",
		"res://data/crops/corn.tres",
	]
	for path in paths:
		var res: Resource = load(path)
		if res is CropDataScript and not res.crop_id.is_empty():
			_crop_registry[res.crop_id] = res


func register_farmable_rect(rect: Rect2i) -> void:
	for y in range(rect.position.y, rect.position.y + rect.size.y):
		for x in range(rect.position.x, rect.position.x + rect.size.x):
			var cell := Vector2i(x, y)
			if not plots.has(cell):
				plots[cell] = {
					"tilled": false,
					"watered": false,
					"crop_id": "",
					"growth_days": 0,
				}
	plots_refreshed.emit()


func is_farmable(cell: Vector2i) -> bool:
	return plots.has(cell)


func get_plot(cell: Vector2i) -> Dictionary:
	return plots.get(cell, {})


func get_crop_data(crop_id: String) -> CropDataScript:
	return _crop_registry.get(crop_id, null) as CropDataScript


func till_soil(cell: Vector2i) -> bool:
	if not plots.has(cell):
		return false
	var plot: Dictionary = plots[cell]
	if plot["tilled"]:
		return false
	plot["tilled"] = true
	plot_changed.emit(cell)
	return true


func plant_seed(cell: Vector2i, crop_id: String) -> bool:
	if not plots.has(cell) or not _crop_registry.has(crop_id):
		return false
	var plot: Dictionary = plots[cell]
	if not plot["tilled"] or not plot["crop_id"].is_empty():
		return false

	var crop: CropDataScript = get_crop_data(crop_id)
	var season_id: String = _get_current_season()
	if crop != null and not crop.valid_seasons.has(season_id):
		action_rejected.emit("%s hanya tumbuh di: %s" % [crop.seed_name, ", ".join(crop.valid_seasons)])
		return false

	plot["crop_id"] = crop_id
	plot["growth_days"] = 0
	plot_changed.emit(cell)
	return true


func water_soil(cell: Vector2i) -> bool:
	if not plots.has(cell):
		return false
	var plot: Dictionary = plots[cell]
	if not plot["tilled"] or plot["watered"]:
		return false
	plot["watered"] = true
	plot_changed.emit(cell)
	return true


func can_harvest(cell: Vector2i) -> bool:
	if not plots.has(cell):
		return false
	var plot: Dictionary = plots[cell]
	var crop_id: String = plot["crop_id"]
	if crop_id.is_empty():
		return false
	var crop: CropDataScript = get_crop_data(crop_id)
	if crop == null:
		return false
	return plot["growth_days"] >= crop.days_to_grow


func harvest_crop(cell: Vector2i) -> CropDataScript:
	if not can_harvest(cell):
		return null
	var plot: Dictionary = plots[cell]
	var crop: CropDataScript = get_crop_data(plot["crop_id"])
	plot["crop_id"] = ""
	plot["growth_days"] = 0
	plot_changed.emit(cell)
	crop_harvested.emit(crop)
	return crop


func get_crop_stage(cell: Vector2i) -> int:
	if not plots.has(cell):
		return 0
	var plot: Dictionary = plots[cell]
	var crop: CropDataScript = get_crop_data(plot["crop_id"])
	if crop == null or crop.days_to_grow <= 0:
		return 0
	var ratio: float = clampf(float(plot["growth_days"]) / float(crop.days_to_grow), 0.0, 1.0)
	var stage: int = int(floor(ratio * float(crop.growth_stages - 1)))
	return clampi(stage, 0, crop.growth_stages - 1)


func advance_day() -> void:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.advance_day()
	else:
		current_day += 1
		_process_new_day("Spring")


func _on_day_started(day: int, season_id: String, _year: int) -> void:
	current_day = day
	_process_new_day(season_id)


func _process_new_day(season_id: String) -> void:
	for cell in plots.keys():
		var plot: Dictionary = plots[cell]
		var crop_id: String = plot["crop_id"]
		if not crop_id.is_empty():
			var crop: CropDataScript = get_crop_data(crop_id)
			if crop != null and not crop.valid_seasons.has(season_id):
				# Out-of-season crops wither when season changes.
				plot["crop_id"] = ""
				plot["growth_days"] = 0
			elif crop != null and plot["watered"] and plot["growth_days"] < crop.days_to_grow:
				plot["growth_days"] += 1
		plot["watered"] = false
	plots_refreshed.emit()
	day_advanced.emit(current_day)


func _get_current_season() -> String:
	var tm: Node = get_node_or_null("/root/TimeManager")
	if tm != null:
		return tm.get_current_season_id()
	return "Spring"
