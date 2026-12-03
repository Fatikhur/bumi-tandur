extends Node
## Centralized Quest Manager (Autoload) for Adventurer Guild quests.
## Tracks Available -> Accepted -> Completed -> Claimed states and grants one-time rewards.

const QuestDataScript := preload("res://scripts/quest/quest_data.gd")

enum Status {
	AVAILABLE = 0,
	ACCEPTED = 1,
	COMPLETED = 2,
	CLAIMED = 3,
}

const DEFAULT_QUEST_PATHS: Array[String] = [
	"res://data/quests/quest_turnip_harvest.tres",
	"res://data/quests/quest_river_fish.tres",
	"res://data/quests/quest_scenic_explore.tres",
	"res://data/quests/quest_slime_hunt.tres",
	"res://data/quests/quest_slime_gel.tres",
	"res://data/quests/quest_bat_hunt.tres",
]

signal quest_updated(quest_id: String)
signal quest_accepted(quest_id: String)
signal quest_completed(quest_id: String)
signal quest_claimed(quest_id: String)

var _quests: Dictionary = {} # quest_id -> QuestData
var _quest_order: Array[String] = []
var _states: Dictionary = {} # quest_id -> {"status": int, "progress": int}


func _ready() -> void:
	_load_quests()
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null and inv.has_signal("inventory_changed"):
		inv.inventory_changed.connect(_on_inventory_changed)


func _load_quests() -> void:
	_quests.clear()
	_quest_order.clear()
	_states.clear()

	var paths: Array[String] = []
	var dir := DirAccess.open("res://data/quests")
	if dir != null:
		dir.list_dir_begin()
		var f: String = dir.get_next()
		while f != "":
			if not dir.current_is_dir() and f.ends_with(".tres"):
				paths.append("res://data/quests/" + f)
			f = dir.get_next()
		dir.list_dir_end()
		paths.sort()
	else:
		paths = DEFAULT_QUEST_PATHS.duplicate()

	for path in paths:
		var res = load(path)
		if res is QuestDataScript and not res.quest_id.is_empty():
			var q := res as QuestDataScript
			_quests[q.quest_id] = q
			_quest_order.append(q.quest_id)
			_states[q.quest_id] = {"status": Status.AVAILABLE, "progress": 0}


func get_all_quests() -> Array:
	var list: Array = []
	for qid in _quest_order:
		if _quests.has(qid):
			list.append(_quests[qid])
	return list


func get_quest_data(quest_id: String) -> QuestDataScript:
	return _quests.get(quest_id, null) as QuestDataScript


func get_status(quest_id: String) -> int:
	if not _states.has(quest_id):
		return Status.AVAILABLE
	return int(_states[quest_id].get("status", Status.AVAILABLE))


func get_progress(quest_id: String) -> int:
	if not _states.has(quest_id):
		return 0
	return int(_states[quest_id].get("progress", 0))


func has_claimable_quests() -> bool:
	for qid in _quest_order:
		if get_status(qid) == Status.COMPLETED:
			return true
	return false


func accept_quest(quest_id: String) -> bool:
	if not _quests.has(quest_id):
		return false
	if get_status(quest_id) != Status.AVAILABLE:
		return false
	_states[quest_id] = {"status": Status.ACCEPTED, "progress": 0}
	quest_accepted.emit(quest_id)
	quest_updated.emit(quest_id)
	_sync_collect_quest(quest_id)
	return true


func report_progress(quest_type: int, target_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	for qid in _quest_order:
		if get_status(qid) != Status.ACCEPTED:
			continue
		var q: QuestDataScript = _quests[qid]
		if int(q.quest_type) != quest_type or q.target_id != target_id:
			continue
		var next_prog: int = mini(q.target_count, get_progress(qid) + amount)
		_states[qid]["progress"] = next_prog
		if next_prog >= q.target_count:
			_states[qid]["status"] = Status.COMPLETED
			quest_completed.emit(qid)
		quest_updated.emit(qid)


func report_area_visited(scene_path: String) -> void:
	report_progress(QuestDataScript.QuestType.EXPLORE, scene_path, 1)


func claim_reward(quest_id: String) -> bool:
	if not _quests.has(quest_id):
		return false
	if get_status(quest_id) != Status.COMPLETED:
		return false

	var q: QuestDataScript = _quests[quest_id]
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if int(q.quest_type) == QuestDataScript.QuestType.COLLECT:
		if inv == null or not inv.has_item(q.target_id, q.target_count):
			_sync_collect_quest(quest_id)
			return false
		if not inv.remove_item(q.target_id, q.target_count):
			return false

	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null and q.reward_gold > 0:
		econ.add_money(q.reward_gold)

	if inv != null and not q.reward_item_id.is_empty() and q.reward_item_count > 0:
		inv.add_item(q.reward_item_id, q.reward_item_count)

	_states[quest_id]["status"] = Status.CLAIMED
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.play_sfx("coin")

	quest_claimed.emit(quest_id)
	quest_updated.emit(quest_id)
	return true


func _on_inventory_changed() -> void:
	for qid in _quest_order:
		var st: int = get_status(qid)
		if st == Status.ACCEPTED or st == Status.COMPLETED:
			_sync_collect_quest(qid)


func _sync_collect_quest(quest_id: String) -> void:
	var q: QuestDataScript = _quests.get(quest_id, null)
	if q == null or int(q.quest_type) != QuestDataScript.QuestType.COLLECT:
		return
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return
	var count: int = mini(q.target_count, inv.get_item_count(q.target_id))
	_states[quest_id]["progress"] = count
	var st: int = get_status(quest_id)
	if count >= q.target_count and st == Status.ACCEPTED:
		_states[quest_id]["status"] = Status.COMPLETED
		quest_completed.emit(quest_id)
	elif count < q.target_count and st == Status.COMPLETED:
		_states[quest_id]["status"] = Status.ACCEPTED
	quest_updated.emit(quest_id)


func export_state() -> Dictionary:
	return _states.duplicate(true)


func import_state(data: Dictionary) -> void:
	for qid in _quest_order:
		if data.has(qid) and data[qid] is Dictionary:
			var entry: Dictionary = data[qid]
			_states[qid] = {
				"status": int(entry.get("status", Status.AVAILABLE)),
				"progress": int(entry.get("progress", 0)),
			}
		else:
			_states[qid] = {"status": Status.AVAILABLE, "progress": 0}
		quest_updated.emit(qid)
