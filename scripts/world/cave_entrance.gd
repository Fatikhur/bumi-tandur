class_name CaveEntrance
extends Node2D
## Reusable 2.5D fantasy dungeon cave mouth with layered depth:
## - TunnelInterior (z = -1) renders the stone flagstones & abyssal cavern behind the player.
## - CliffArchOverhead (z = 15) renders the sculpted rocky cliff, ancient carved archway,
##   stalactites, fiery torches, glowing runes & crystals above the player so they walk INSIDE.
## - GuildAmbientLight adds warm-vs-cool fantasy lighting (flickering torches + arcane crystals).

const AmbientLightScript := preload("res://scripts/world/guild_ambient_light.gd")

enum MouthDirection {
	EAST_MOUTH = 0,
	NORTH_MOUTH = 1,
}

@export var cave_texture: Texture2D
@export var mouth_direction: MouthDirection = MouthDirection.EAST_MOUTH
@export var enable_colliders: bool = true
@export var enable_arcane_glow: bool = true


func _ready() -> void:
	_build_layers()
	if enable_colliders:
		_build_colliders()
	if enable_arcane_glow:
		_build_arcane_effects()


func _build_layers() -> void:
	if cave_texture == null:
		return
	var half_w: int = int(cave_texture.get_width() / 2)
	var tex_h: int = cave_texture.get_height()

	var tunnel := Sprite2D.new()
	tunnel.name = "TunnelInterior"
	tunnel.texture = cave_texture
	tunnel.region_enabled = true
	tunnel.region_rect = Rect2(0, 0, half_w, tex_h)
	tunnel.z_index = -1
	add_child(tunnel)

	var arch := Sprite2D.new()
	arch.name = "CliffArchOverhead"
	arch.texture = cave_texture
	arch.region_enabled = true
	arch.region_rect = Rect2(half_w, 0, half_w, tex_h)
	arch.z_index = 15
	add_child(arch)


func _build_colliders() -> void:
	var body := StaticBody2D.new()
	body.name = "CliffColliders"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)

	if mouth_direction == MouthDirection.EAST_MOUTH:
		# Solid cliff shoulder strictly above the 32px road (river already bounds south)
		_add_box(body, "NorthCliff", Vector2(6.0, -10.0), Vector2(56.0, 22.0))
	else:
		# Solid cliff shoulders left and right of the 36px cavern opening
		_add_box(body, "WestCliff", Vector2(-42.0, 18.0), Vector2(44.0, 38.0))
		_add_box(body, "EastCliff", Vector2(42.0, 18.0), Vector2(44.0, 38.0))


func _add_box(parent: StaticBody2D, col_name: String, pos: Vector2, box_size: Vector2) -> void:
	var shape_node := CollisionShape2D.new()
	shape_node.name = col_name
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = box_size
	shape_node.shape = rect_shape
	shape_node.position = pos
	parent.add_child(shape_node)


func _build_arcane_effects() -> void:
	if mouth_direction == MouthDirection.EAST_MOUTH:
		# Warm flickering dungeon torch on upper-left cliff shoulder (well above river)
		_add_light("TorchGlowTop", Vector2(-23.0, -8.0), Color(1.0, 0.58, 0.18, 1.0), 24.0, 0.44, true, Color(1.0, 0.78, 0.32, 0.85), 4, 6.4)
		# Cool arcane rune keystone & cliffside crystal glow
		_add_light("RuneGlow", Vector2(-8.0, -8.0), Color(0.36, 0.88, 1.0, 1.0), 20.0, 0.36, false)
		_add_light("CrystalGlow", Vector2(16.0, 24.0), Color(0.36, 0.84, 1.0, 1.0), 18.0, 0.28, false)
		_add_light("CaveMistGlow", Vector2(-10.0, 18.0), Color(0.34, 0.64, 0.98, 1.0), 24.0, 0.22, true, Color(0.58, 0.92, 1.0, 0.75), 4, 2.4)
	else:
		# Twin warm fiery dungeon torches on the carved pillars
		_add_light("TorchGlowL", Vector2(-25.0, 10.0), Color(1.0, 0.58, 0.18, 1.0), 28.0, 0.46, true, Color(1.0, 0.78, 0.32, 0.85), 4, 6.2)
		_add_light("TorchGlowR", Vector2(25.0, 10.0), Color(1.0, 0.58, 0.18, 1.0), 28.0, 0.46, true, Color(1.0, 0.78, 0.32, 0.85), 4, 6.6)
		# Cool arcane rune keystone & crystal clusters
		_add_light("RuneGlow", Vector2(0.0, -10.0), Color(0.36, 0.88, 1.0, 1.0), 24.0, 0.38, false)
		_add_light("CrystalGlowL", Vector2(-36.0, 34.0), Color(0.36, 0.84, 1.0, 1.0), 20.0, 0.28, false)
		_add_light("CrystalGlowR", Vector2(36.0, 34.0), Color(0.36, 0.84, 1.0, 1.0), 20.0, 0.28, false)
		_add_light("CaveMistGlow", Vector2(0.0, 14.0), Color(0.34, 0.64, 0.98, 1.0), 32.0, 0.22, true, Color(0.58, 0.92, 1.0, 0.75), 5, 2.4)


func _add_light(
	light_name: String,
	pos: Vector2,
	col: Color,
	radius: float,
	alpha: float,
	with_particles: bool,
	p_color: Color = Color(0.58, 0.92, 1.0, 0.75),
	p_amount: int = 5,
	speed: float = 2.8
) -> void:
	var light := AmbientLightScript.new()
	light.name = light_name
	light.position = pos
	light.z_index = 16
	light.glow_color = col
	light.glow_radius = radius
	light.base_alpha = alpha
	light.flicker_speed = speed
	light.flicker_amount = 0.12 if speed > 4.0 else 0.07
	light.emit_particles = with_particles
	light.particle_color = p_color
	light.particle_amount = p_amount
	add_child(light)
