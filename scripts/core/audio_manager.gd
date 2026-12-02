extends Node
## Global audio manager for cozy background music and pooled sound effects.
## Autoloaded as AudioManager.

signal mute_changed(muted: bool)

const SFX_POOL_SIZE: int = 6
const BGM_PATH: String = "res://assets/audio/bgm_cozy.wav"
const SFX_PATHS: Dictionary = {
	"hoe": "res://assets/audio/sfx_hoe.wav",
	"plant": "res://assets/audio/sfx_plant.wav",
	"water": "res://assets/audio/sfx_water.wav",
	"harvest": "res://assets/audio/sfx_harvest.wav",
	"coin": "res://assets/audio/sfx_coin.wav",
	"ui": "res://assets/audio/sfx_ui.wav",
	"catch": "res://assets/audio/sfx_catch.wav",
}

var is_muted: bool = false
var _bgm_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_streams: Dictionary = {}
var _pool_cursor: int = 0


func _ready() -> void:
	_setup_players()
	_load_streams()
	_connect_global_events()
	_start_bgm()


func _setup_players() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -12.0
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)

	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.volume_db = -6.0
		add_child(player)
		_sfx_pool.append(player)


func _load_streams() -> void:
	if ResourceLoader.exists(BGM_PATH):
		_bgm_player.stream = load(BGM_PATH) as AudioStream
	for key in SFX_PATHS.keys():
		var path: String = SFX_PATHS[key]
		if ResourceLoader.exists(path):
			_sfx_streams[key] = load(path) as AudioStream


func _connect_global_events() -> void:
	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null:
		econ.transaction_completed.connect(func(_msg: String) -> void: play_sfx("coin"))

	var sm: Node = get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.game_saved.connect(func(ok: bool) -> void:
			if ok:
				play_sfx("ui")
		)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mute"):
		toggle_mute()
		get_viewport().set_input_as_handled()


func _start_bgm() -> void:
	if not is_muted and _bgm_player.stream != null and not _bgm_player.playing:
		_bgm_player.play()


func _on_bgm_finished() -> void:
	if not is_muted and _bgm_player.stream != null:
		_bgm_player.play()


func play_sfx(sfx_name: String) -> void:
	if is_muted or not _sfx_streams.has(sfx_name) or _sfx_pool.is_empty():
		return
	var player: AudioStreamPlayer = _sfx_pool[_pool_cursor]
	_pool_cursor = (_pool_cursor + 1) % _sfx_pool.size()
	player.stream = _sfx_streams[sfx_name]
	player.play()


func set_muted(muted: bool) -> void:
	is_muted = muted
	if is_muted:
		_bgm_player.stop()
	else:
		_start_bgm()
	mute_changed.emit(is_muted)


func toggle_mute() -> bool:
	set_muted(not is_muted)
	return is_muted
