class_name LootDrop
extends Area2D
## Collectible material drop spawned by defeated monsters; adds item to InventoryManager on pickup.

const ITEMS_TEX_PATH: String = "res://assets/items/items_placeholder.png"

@export var item_id: String = "slime_gel"
@export var amount: int = 1

@onready var sprite: Sprite2D = $Sprite2D

var _bob_time: float = 0.0
var _picked: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_setup_icon()


func setup(p_item_id: String, p_amount: int = 1) -> void:
	item_id = p_item_id
	amount = p_amount
	if is_inside_tree():
		_setup_icon()


func _setup_icon() -> void:
	if sprite == null or not ResourceLoader.exists(ITEMS_TEX_PATH):
		return
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var icon_idx: int = 0
	if inv != null:
		var data = inv.get_item_data(item_id)
		if data != null:
			icon_idx = data.icon_index
	sprite.texture = load(ITEMS_TEX_PATH) as Texture2D
	sprite.region_enabled = true
	sprite.region_rect = Rect2(icon_idx * 16, 0, 16, 16)


func _process(delta: float) -> void:
	_bob_time += delta * 5.0
	if sprite != null:
		sprite.position.y = -4.0 - absf(sin(_bob_time)) * 2.5


func _on_body_entered(body: Node) -> void:
	if _picked or not body.is_in_group("player"):
		return
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return
	var leftover: int = inv.add_item(item_id, amount)
	if leftover < amount:
		_picked = true
		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null:
			am.play_sfx("coin")
		queue_free()
