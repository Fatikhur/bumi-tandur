class_name QuestData
extends Resource
## Data-driven definition for an Adventurer Guild quest.

enum QuestType {
	HARVEST = 0,
	FISH = 1,
	EXPLORE = 2,
	DEFEAT = 3,
	COLLECT = 4,
}

@export var quest_id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var quest_type: QuestType = QuestType.COLLECT
@export var target_id: String = ""
@export var target_count: int = 1
@export var reward_gold: int = 50
@export var reward_item_id: String = ""
@export var reward_item_count: int = 0
