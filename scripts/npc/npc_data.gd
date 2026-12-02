class_name NPCData
extends Resource
## Data-driven definition for a village NPC (identity, time-based dialogues, schedule, shop flag).

@export var npc_id: String = ""
@export var npc_name: String = ""
@export var role: String = "Penduduk Desa"
@export var sprite_row: int = 0
@export var is_merchant: bool = false
@export var shop_categories: Array[int] = []

@export_multiline var dialogues_morning: Array[String] = []
@export_multiline var dialogues_afternoon: Array[String] = []
@export_multiline var dialogues_evening: Array[String] = []

## Array of Dictionaries: [{"hour": 6, "position": Vector2(300, 150)}, ...]
@export var schedule: Array[Dictionary] = []
