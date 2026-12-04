extends Sprite2D
## Displays a 32x32 prop slice from interior_props.png safely.

const PROPS_TEX_PATH: String = "res://assets/environment/farm/interior_props.png"

@export var prop_index: int = 0


func _ready() -> void:
	if ResourceLoader.exists(PROPS_TEX_PATH):
		texture = load(PROPS_TEX_PATH) as Texture2D
		region_enabled = true
		region_rect = Rect2(prop_index * 32, 0, 32, 32)
