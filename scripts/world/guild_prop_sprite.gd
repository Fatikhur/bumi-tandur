class_name GuildPropSprite
extends Sprite2D
## Displays a named fantasy prop slice from guild_interior_props.png using
## static region definitions for clean, reusable scene composition.

const PROPS_TEX_PATH: String = "res://assets/environment/guild/guild_interior_props.png"

const PROP_REGIONS: Dictionary = {
	&"reception_counter": Rect2(0, 0, 64, 36),
	&"quest_board": Rect2(64, 0, 36, 40),
	&"bookshelf": Rect2(100, 0, 32, 44),
	&"fireplace": Rect2(132, 0, 48, 44),
	&"knight_armor": Rect2(180, 0, 32, 44),
	&"tactical_map": Rect2(212, 0, 44, 40),
	&"banquet_table": Rect2(0, 48, 48, 32),
	&"mana_crystal": Rect2(48, 48, 32, 40),
	&"alchemy_station": Rect2(80, 48, 36, 40),
	&"weapon_rack": Rect2(116, 48, 36, 36),
	&"trophy_plaque": Rect2(152, 48, 32, 36),
	&"brazier": Rect2(184, 48, 24, 36),
	&"planter": Rect2(208, 48, 24, 32),
	&"vault_chest": Rect2(232, 48, 24, 28),
	&"bench": Rect2(0, 96, 32, 16),
	&"banner_crimson": Rect2(32, 96, 24, 32),
	&"banner_navy": Rect2(56, 96, 24, 32),
}

@export var prop_id: StringName = &"reception_counter"


func _ready() -> void:
	apply_prop(prop_id)


func apply_prop(id: StringName) -> void:
	prop_id = id
	if not ResourceLoader.exists(PROPS_TEX_PATH):
		return
	texture = load(PROPS_TEX_PATH) as Texture2D
	region_enabled = true
	if PROP_REGIONS.has(id):
		region_rect = PROP_REGIONS[id] as Rect2
	else:
		region_rect = PROP_REGIONS[&"reception_counter"] as Rect2
