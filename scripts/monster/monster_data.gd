class_name MonsterData
extends Resource
## Data-driven definition for a Fantasy RPG monster.

@export var monster_id: String = ""
@export var monster_name: String = "Slime"
@export var sprite_row: int = 0
@export var tint_color: Color = Color(1, 1, 1, 1)
@export var max_hp: int = 40
@export var attack_damage: int = 10
@export var move_speed: float = 36.0
@export var detection_range: float = 110.0
@export var attack_range: float = 18.0
@export var attack_cooldown: float = 1.0
@export var loot_item_id: String = "slime_gel"
@export var loot_chance: float = 0.85
