class_name CropData
extends Resource
## Data-driven definition for a farmable crop in Bumi Tandur.

@export var crop_id: String = ""
@export var crop_name: String = ""
@export var seed_name: String = ""
@export var days_to_grow: int = 3
@export var growth_stages: int = 4
@export var sell_price: int = 25
@export var valid_seasons: Array[String] = ["Spring"]
@export var sprite_row: int = 0
