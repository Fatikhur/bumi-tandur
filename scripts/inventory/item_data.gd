class_name ItemData
extends Resource
## Data-driven definition for any inventory item (tools, seeds, crops, fish, materials).

enum Category {
	TOOL = 0,
	SEED = 1,
	CROP = 2,
	FISH = 3,
	MATERIAL = 4,
	WEAPON = 5,
	CONSUMABLE = 6,
}

@export var item_id: String = ""
@export var item_name: String = ""
@export var category: Category = Category.MATERIAL
@export var max_stack: int = 99
@export var buy_price: int = 0
@export var sell_price: int = 0
@export var crop_id: String = ""
@export var attack_damage: int = 0
@export var heal_amount: int = 0
@export var icon_index: int = 0
@export var icon_texture: Texture2D
@export_multiline var description: String = ""
