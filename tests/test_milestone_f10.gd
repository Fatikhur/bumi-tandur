extends SceneTree
## Headless verification for Milestone F10 — Save/Load Integration & World Polish.

const MAIN_SCENE_PATH := "res://scenes/main/main.tscn"


func _init() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var sm: Node = root.get_node("SaveManager")
	var had_prev_save: bool = sm.has_save()
	var prev_save_bytes: PackedByteArray = PackedByteArray()
	if had_prev_save:
		var rf := FileAccess.open(sm.SAVE_PATH, FileAccess.READ)
		if rf != null:
			prev_save_bytes = rf.get_buffer(rf.get_length())
			rf.close()

	var packed: PackedScene = load(MAIN_SCENE_PATH)
	if packed == null:
		push_error("Failed to load main.tscn")
		quit(1)
		return

	var main: Node = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	if main.pause_menu != null and main.pause_menu.is_open():
		main.pause_menu.close()
		await process_frame

	var qm: Node = root.get_node("QuestManager")
	var player: Node2D = main.get_node("Player")
	var combat: Node = player.get_combat()

	# 1. Enter DungeonWorld, open Chest_1, take 35 damage, progress quest_slime_hunt
	await main.change_world("res://scenes/world/dungeon_world.tscn", "FromScenicSpawn")
	await process_frame
	var dungeon: Node = main.get_node("WorldContainer/DungeonWorld")
	var chest1: Area2D = dungeon.get_node("Props/Chest_1/Interactable")
	chest1._on_interact(player)
	await process_frame
	if main.message_box != null and main.message_box.is_open():
		main.message_box.close()
		await process_frame

	combat.health.take_damage(35, null)
	qm.accept_quest("quest_slime_hunt")
	dungeon.get_node("Monsters/Slime_1").health.take_damage(999, player)
	await process_frame

	# 2. Save via Main
	main._on_pause_save()
	await process_frame

	# 3. Mutate in-memory state and move to FarmWorld
	combat.heal_full()
	qm.import_state({})
	sm.opened_chests.clear()
	sm.defeated_monsters.clear()
	sm.mined_nodes.clear()
	await main.change_world("res://scenes/world/farm_world.tscn", "VillageReturnSpawn")
	await process_frame

	# 4. Load via Main and verify all v3 state restored
	await main._on_pause_load()
	await process_frame

	if main.get_node_or_null("WorldContainer/DungeonWorld") == null:
		push_error("Expected to load back into DungeonWorld")
		quit(1)
		return
	if combat.health.current_hp != 65:
		push_error("Expected restored HP 65, got %d" % combat.health.current_hp)
		quit(1)
		return
	if qm.get_status("quest_slime_hunt") != 1 or qm.get_progress("quest_slime_hunt") != 1:
		push_error("Quest state did not restore (st=%d, prog=%d)" % [qm.get_status("quest_slime_hunt"), qm.get_progress("quest_slime_hunt")])
		quit(1)
		return
	var loaded_chest1: Area2D = main.get_node("WorldContainer/DungeonWorld/Props/Chest_1/Interactable")
	if not sm.is_chest_opened("dungeon_chest_1") or not loaded_chest1.is_opened:
		push_error("Dungeon chest opened state did not restore")
		quit(1)
		return
	if main.get_node_or_null("WorldContainer/DungeonWorld/Monsters/Slime_1") != null:
		push_error("Defeated monster Slime_1 respawned after load!")
		quit(1)
		return

	# 5. Leaving DungeonWorld resets monsters & mining nodes, while Chest_1 stays opened until next day
	await main.change_world("res://scenes/world/scenic_world.tscn", "FromDungeonSpawn")
	await process_frame
	if sm.is_monster_defeated("Slime_1") or not sm.is_chest_opened("dungeon_chest_1"):
		push_error("Expected monsters reset on leaving dungeon, but chest still opened same day")
		quit(1)
		return
	var tm: Node = root.get_node("TimeManager")
	tm.advance_day()
	await process_frame
	if sm.is_chest_opened("dungeon_chest_1"):
		push_error("Expected DungeonChest to reset on new day!")
		quit(1)
		return

	# Restore original save file state if any
	if had_prev_save:
		var wf := FileAccess.open(sm.SAVE_PATH, FileAccess.WRITE)
		if wf != null:
			wf.store_buffer(prev_save_bytes)
			wf.close()
	elif FileAccess.file_exists(sm.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(sm.SAVE_PATH))

	print("MILESTONE_F10_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
