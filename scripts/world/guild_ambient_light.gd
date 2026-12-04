class_name GuildAmbientLight
extends Node2D
## Reusable ambient glow and particle component for fantasy torches, braziers,
## hearth firelight, and arcane mana crystals. Uses a shared radial texture to
## avoid redundant allocations.

static var _shared_glow_tex: Texture2D = null

@export var glow_color: Color = Color(1.0, 0.72, 0.30, 1.0)
@export var glow_radius: float = 28.0
@export_range(0.05, 1.0) var base_alpha: float = 0.42
@export var flicker_speed: float = 5.5
@export_range(0.0, 0.35) var flicker_amount: float = 0.12
@export var emit_particles: bool = true
@export var particle_color: Color = Color(1.0, 0.86, 0.42, 0.85)
@export var particle_amount: int = 6

var _glow_sprite: Sprite2D = null
var _particles: CPUParticles2D = null
var _time_offset: float = 0.0
var _elapsed: float = 0.0


func _ready() -> void:
	_time_offset = float(get_instance_id() % 97) * 0.37
	_setup_glow_sprite()
	if emit_particles:
		_setup_particles()


func _process(delta: float) -> void:
	if _glow_sprite == null:
		return
	_elapsed += delta
	var wave: float = sin((_elapsed + _time_offset) * flicker_speed) * 0.65 \
		+ sin((_elapsed + _time_offset) * flicker_speed * 2.3) * 0.35
	var alpha: float = clampf(base_alpha + wave * flicker_amount, 0.05, 1.0)
	_glow_sprite.modulate = Color(glow_color.r, glow_color.g, glow_color.b, alpha)
	var scale_factor: float = (glow_radius / 32.0) * (1.0 + wave * 0.06)
	_glow_sprite.scale = Vector2(scale_factor, scale_factor)


func _setup_glow_sprite() -> void:
	_glow_sprite = Sprite2D.new()
	_glow_sprite.name = "GlowSprite"
	_glow_sprite.texture = _get_or_create_glow_texture()
	_glow_sprite.z_index = 6
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow_sprite.material = mat
	var initial_scale: float = glow_radius / 32.0
	_glow_sprite.scale = Vector2(initial_scale, initial_scale)
	_glow_sprite.modulate = Color(glow_color.r, glow_color.g, glow_color.b, base_alpha)
	add_child(_glow_sprite)


func _setup_particles() -> void:
	_particles = CPUParticles2D.new()
	_particles.name = "AmbientParticles"
	_particles.z_index = 7
	_particles.amount = particle_amount
	_particles.lifetime = 1.6
	_particles.preprocess = 0.8
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_particles.emission_sphere_radius = 4.5
	_particles.direction = Vector2(0.0, -1.0)
	_particles.spread = 28.0
	_particles.gravity = Vector2(0.0, -4.0)
	_particles.initial_velocity_min = 6.0
	_particles.initial_velocity_max = 14.0
	_particles.scale_amount_min = 1.0
	_particles.scale_amount_max = 2.0
	_particles.color = particle_color
	add_child(_particles)


static func _get_or_create_glow_texture() -> Texture2D:
	if _shared_glow_tex != null:
		return _shared_glow_tex
	var size: int = 64
	var center: float = float(size) * 0.5
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		for x in range(size):
			var dx: float = (float(x) + 0.5 - center) / center
			var dy: float = (float(y) + 0.5 - center) / center
			var dist: float = sqrt(dx * dx + dy * dy)
			var falloff: float = clampf(1.0 - dist, 0.0, 1.0)
			falloff = falloff * falloff
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, falloff))
	_shared_glow_tex = ImageTexture.create_from_image(img)
	return _shared_glow_tex
