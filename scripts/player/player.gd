class_name Player
extends CharacterBody2D
## Top-down 2D player controller for Bumi Tandur.
## Handles 4-directional movement, facing direction, and tool/action animations.

const Interactor := preload("res://scripts/player/interactor.gd")
const PlayerFarming := preload("res://scripts/player/player_farming.gd")
const PlayerCombat := preload("res://scripts/player/player_combat.gd")
const ACTION_TEX_PATH: String = "res://assets/characters/player_actions_placeholder.png"

@export var move_speed: float = 90.0

var facing_direction: Vector2 = Vector2.DOWN
var _is_performing_action: bool = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interactor: Interactor = $Interactor
@onready var player_farming: PlayerFarming = $PlayerFarming
@onready var player_combat: PlayerCombat = $PlayerCombat


func _ready() -> void:
	add_to_group("player")
	_register_action_animations()
	if animated_sprite != null:
		animated_sprite.animation_finished.connect(_on_animation_finished)


func get_interactor() -> Interactor:
	return interactor


func get_farming() -> PlayerFarming:
	return player_farming


func get_combat() -> PlayerCombat:
	return player_combat


func is_performing_action() -> bool:
	return _is_performing_action


func play_action(action_name: String) -> void:
	if _is_performing_action or animated_sprite == null:
		return
	var anim_name: String = "%s_%s" % [action_name, _get_direction_name(facing_direction)]
	if animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation(anim_name):
		_is_performing_action = true
		velocity = Vector2.ZERO
		animated_sprite.play(anim_name)


func start_continuous_action(action_name: String) -> void:
	if animated_sprite == null:
		return
	var anim_name: String = "%s_%s" % [action_name, _get_direction_name(facing_direction)]
	if animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation(anim_name):
		_is_performing_action = true
		velocity = Vector2.ZERO
		animated_sprite.play(anim_name)


func stop_action() -> void:
	_is_performing_action = false
	_update_animation(false)


func _physics_process(_delta: float) -> void:
	if _is_performing_action:
		velocity = Vector2.ZERO
		return

	var input_direction: Vector2 = _get_input_direction()
	velocity = input_direction * move_speed
	move_and_slide()
	_update_facing(input_direction)
	_update_animation(input_direction != Vector2.ZERO)


func _get_input_direction() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


func _update_facing(input_direction: Vector2) -> void:
	if input_direction == Vector2.ZERO:
		return

	# Prioritize horizontal or vertical cleanly for 4-directional animations.
	if absf(input_direction.x) >= absf(input_direction.y):
		facing_direction = Vector2.RIGHT if input_direction.x > 0.0 else Vector2.LEFT
	else:
		facing_direction = Vector2.DOWN if input_direction.y > 0.0 else Vector2.UP


func _update_animation(is_moving: bool) -> void:
	if animated_sprite == null:
		return

	var state_prefix: String = "walk" if is_moving else "idle"
	var dir_suffix: String = _get_direction_name(facing_direction)
	var anim_name: String = "%s_%s" % [state_prefix, dir_suffix]

	if animated_sprite.animation != anim_name:
		animated_sprite.play(anim_name)
	elif not animated_sprite.is_playing():
		animated_sprite.play(anim_name)


func _on_animation_finished() -> void:
	if _is_performing_action:
		_is_performing_action = false
		_update_animation(false)


func _register_action_animations() -> void:
	if animated_sprite == null or animated_sprite.sprite_frames == null:
		return
	if not ResourceLoader.exists(ACTION_TEX_PATH):
		return
	var tex: Texture2D = load(ACTION_TEX_PATH) as Texture2D
	if tex == null:
		return

	var frames: SpriteFrames = animated_sprite.sprite_frames
	var actions: Array[String] = ["hoe", "water", "harvest", "plant", "fish", "catch"]
	var dirs: Array[String] = ["down", "up", "left", "right"]

	for action_idx in range(actions.size()):
		var is_looping: bool = (actions[action_idx] == "fish")
		for dir_idx in range(dirs.size()):
			var anim_name: String = "%s_%s" % [actions[action_idx], dirs[dir_idx]]
			if frames.has_animation(anim_name):
				continue
			frames.add_animation(anim_name)
			frames.set_animation_loop(anim_name, is_looping)
			frames.set_animation_speed(anim_name, 4.0 if is_looping else 7.5)
			for f in range(2):
				var atlas := AtlasTexture.new()
				atlas.atlas = tex
				atlas.region = Rect2((action_idx * 2 + f) * 16, dir_idx * 24, 16, 24)
				frames.add_frame(anim_name, atlas)


func _get_direction_name(dir: Vector2) -> String:
	if dir == Vector2.UP:
		return "up"
	if dir == Vector2.LEFT:
		return "left"
	if dir == Vector2.RIGHT:
		return "right"
	return "down"
