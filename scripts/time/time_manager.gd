extends Node
## Global in-game clock, calendar, and season manager (single source of truth).
## Autoloaded as TimeManager.

const SeasonDataScript := preload("res://scripts/time/season_data.gd")

signal time_changed(hour: int, minute: int)
signal day_started(day: int, season_id: String, year: int)
signal season_changed(season_id: String)
signal weather_changed(weather_id: int)

enum Weather { SUNNY = 0, RAINY = 1, SNOWY = 2 }

@export var seconds_per_10_minutes: float = 5.0
@export var start_hour: int = 6
@export var end_of_day_hour: int = 24

var seasons: Array[SeasonDataScript] = []
var current_year: int = 1
var current_season_index: int = 0
var current_day: int = 1
var current_hour: int = 6
var current_minute: int = 0
var current_weather: int = Weather.SUNNY
var is_paused: bool = false

var _elapsed: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_load_seasons()
	current_hour = start_hour
	current_minute = 0
	current_weather = Weather.SUNNY


func _load_seasons() -> void:
	seasons.clear()
	var paths: Array[String] = [
		"res://data/seasons/spring.tres",
		"res://data/seasons/summer.tres",
		"res://data/seasons/autumn.tres",
		"res://data/seasons/winter.tres",
	]
	for path in paths:
		var res: Resource = load(path)
		if res is SeasonDataScript:
			seasons.append(res as SeasonDataScript)


func _process(delta: float) -> void:
	if is_paused or seconds_per_10_minutes <= 0.0:
		return
	_elapsed += delta
	if _elapsed >= seconds_per_10_minutes:
		_elapsed -= seconds_per_10_minutes
		_advance_minutes(10)


func _advance_minutes(minutes: int) -> void:
	current_minute += minutes
	while current_minute >= 60:
		current_minute -= 60
		current_hour += 1

	if current_hour >= end_of_day_hour:
		advance_day()
		return

	time_changed.emit(current_hour, current_minute)


func advance_day() -> void:
	var old_season: String = get_current_season_id()
	var season_data: SeasonDataScript = get_current_season_data()
	var max_days: int = season_data.days_in_season if season_data != null else 28

	current_day += 1
	if current_day > max_days:
		current_day = 1
		if seasons.size() > 0:
			current_season_index += 1
			if current_season_index >= seasons.size():
				current_season_index = 0
				current_year += 1

	current_hour = start_hour
	current_minute = 0
	_elapsed = 0.0

	var new_season: String = get_current_season_id()
	if new_season != old_season:
		season_changed.emit(new_season)

	_roll_weather(new_season)
	time_changed.emit(current_hour, current_minute)
	day_started.emit(current_day, new_season, current_year)


func _roll_weather(season_id: String) -> void:
	var r: float = _rng.randf()
	if season_id == "Winter":
		current_weather = Weather.SNOWY if r < 0.5 else Weather.SUNNY
	else:
		current_weather = Weather.RAINY if r < 0.25 else Weather.SUNNY
	weather_changed.emit(current_weather)


func get_weather_name() -> String:
	match current_weather:
		Weather.RAINY:
			return "Hujan"
		Weather.SNOWY:
			return "Bersalju"
		_:
			return "Cerah"


func get_current_season_data() -> SeasonDataScript:
	if seasons.is_empty():
		return null
	return seasons[clampi(current_season_index, 0, seasons.size() - 1)]


func get_current_season_id() -> String:
	var s: SeasonDataScript = get_current_season_data()
	return s.season_id if s != null else "Spring"


func get_formatted_time() -> String:
	return "%02d:%02d" % [current_hour % 24, current_minute]


func get_formatted_date() -> String:
	var s: SeasonDataScript = get_current_season_data()
	var s_name: String = s.display_name if s != null else "Spring"
	return "Th %d • %s • Hari %d" % [current_year, s_name, current_day]
