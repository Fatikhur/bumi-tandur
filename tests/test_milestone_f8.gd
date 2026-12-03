extends SceneTree
## Headless verification for Milestone F8 — Quest Integration (Monster, Loot, Dungeon, Rewards).

const MAIN_SCENE_PATH := "res://scenes/main/main.tscn"


func _init() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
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
	if qm.get_all_quests().size() < 6:
		push_error("Expected at least 6 quests, got %d" % qm.get_all_quests().size())
		quit(1)
		return

	# 1. Accept monster hunt & loot collect quests
	if not qm.accept_quest("quest_slime_hunt") or not qm.accept_quest("quest_slime_gel"):
		push_error("Failed to accept monster/loot quests")
		quit(1)
		return

	# 2. Enter DungeonWorld and defeat 3 Slimes -> auto-completes quest_slime_hunt
	await main.change_world("res://scenes/world/dungeon_world.tscn", "FromScenicSpawn")
	await process_frame
	var dungeon: Node = main.get_node("WorldContainer/DungeonWorld")
	var slimes := [
		dungeon.get_node("Monsters/Slime_1"),
		dungeon.get_node("Monsters/Slime_2"),
		dungeon.get_node("Monsters/Slime_3"),
	]
	for i in range(slimes.size()):
		slimes[i].health.take_damage(999, main.get_node("Player"))
		await process_frame
		if qm.get_progress("quest_slime_hunt") != i + 1:
			push_error("Expected quest_slime_hunt progress %d, got %d" % [i + 1, qm.get_progress("quest_slime_hunt")])
			quit(1)
			return

	if qm.get_status("quest_slime_hunt") != 2: # COMPLETED
		push_error("quest_slime_hunt did not complete after 3 slimes")
		quit(1)
		return
	if not qm.has_claimable_quests():
		push_error("has_claimable_quests() should be true")
		quit(1)
		return

	# Verify FarmingHUD completion banner updated
	var hud: Node = main.get_node("FarmingHUD")
	if not hud.area_label.text.begins_with("Quest Selesai:"):
		push_error("Expected HUD completion banner, got: %s" % hud.area_label.text)
		quit(1)
		return

	# 3. Collect 2 slime_gel -> auto-completes quest_slime_gel
	var inv: Node = root.get_node("InventoryManager")
	inv.add_item("slime_gel", 2)
	await process_frame
	if qm.get_status("quest_slime_gel") != 2:
		push_error("quest_slime_gel did not auto-complete after 2 slime_gel")
		quit(1)
		return

	# 4. Claim both quests once -> verify gold, corn_seed, slime_gel consumed, no double claim
	var econ: Node = root.get_node("EconomyManager")
	var money_before: int = econ.money
	var corn_before: int = inv.get_item_count("corn_seed")
	if not qm.claim_reward("quest_slime_hunt") or not qm.claim_reward("quest_slime_gel"):
		push_error("Failed to claim completed quests")
		quit(1)
		return
	if econ.money != money_before + 185:
		push_error("Expected +185 G total reward, got %d -> %d" % [money_before, econ.money])
		quit(1)
		return
	if inv.get_item_count("corn_seed") != corn_before + 3 or inv.get_item_count("slime_gel") != 0:
		push_error("Unexpected item counts after claim")
		quit(1)
		return
	if qm.claim_reward("quest_slime_hunt") or qm.claim_reward("quest_slime_gel"):
		push_error("Double claim should be blocked!")
		quit(1)
		return

	print("MILESTONE_F8_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
