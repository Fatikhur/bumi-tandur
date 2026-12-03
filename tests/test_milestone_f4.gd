extends SceneTree
## Headless verification for Milestone F4 — Adventurer Guild & Quest Board.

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

	# 1. Verify GuildDistrictWorld has GuildPortal, FromGuildSpawn, and TrainingDummy
	await main.change_world("res://scenes/world/guild_district_world.tscn", "FromPlazaSpawn")
	await process_frame
	var guild_dist: Node = main.get_node_or_null("WorldContainer/GuildDistrictWorld")
	if guild_dist == null or guild_dist.get_node_or_null("GuildPortal") == null or guild_dist.get_node_or_null("FromGuildSpawn") == null:
		push_error("GuildDistrictWorld missing GuildPortal or FromGuildSpawn")
		quit(1)
		return

	# 2. Enter GuildInterior
	await main.change_world("res://scenes/world/guild_interior.tscn", "FromVillageSpawn")
	await process_frame
	var guild: Node = main.get_node_or_null("WorldContainer/GuildInterior")
	if guild == null:
		push_error("GuildInterior failed to load")
		quit(1)
		return
	if guild.get_node_or_null("Furniture/KaptenArya") == null or guild.get_node_or_null("Furniture/QuestBoard/Interactable") == null:
		push_error("GuildInterior missing KaptenArya or QuestBoard")
		quit(1)
		return

	# 3. Verify QuestManager & QuestBoardUI
	var qm: Node = root.get_node_or_null("QuestManager")
	var qb: Node = get_first_node_in_group("quest_board_ui")
	if qm == null or qb == null:
		push_error("QuestManager or QuestBoardUI not found")
		quit(1)
		return

	var quests: Array = qm.get_all_quests()
	if quests.size() < 3:
		push_error("Expected at least 3 quests, got %d" % quests.size())
		quit(1)
		return

	# Open QuestBoardUI in board mode
	qb.open(true)
	await process_frame
	if not qb.is_open():
		push_error("QuestBoardUI failed to open")
		quit(1)
		return

	# Accept explore quest and visit ScenicWorld -> auto-completes -> claim reward
	if not qm.accept_quest("quest_scenic_explore"):
		push_error("Failed to accept quest_scenic_explore")
		quit(1)
		return
	qb.close()
	await process_frame

	var hud: Node = main.get_node_or_null("FarmingHUD")
	if hud == null or not hud.quest_tracker_panel.visible:
		push_error("FarmingHUD QuestTrackerPanel did not become visible after accepting quest")
		quit(1)
		return

	await main.change_world("res://scenes/world/scenic_world.tscn", "FromVillageSpawn")
	await process_frame
	if qm.get_status("quest_scenic_explore") != 2: # COMPLETED
		push_error("quest_scenic_explore did not auto-complete on visiting ScenicWorld (status=%d)" % qm.get_status("quest_scenic_explore"))
		quit(1)
		return

	var econ: Node = root.get_node("EconomyManager")
	var money_before: int = econ.money
	if not qm.claim_reward("quest_scenic_explore"):
		push_error("Failed to claim quest_scenic_explore reward")
		quit(1)
		return
	if econ.money != money_before + 50:
		push_error("Expected +50 G reward, got %d -> %d" % [money_before, econ.money])
		quit(1)
		return
	# Ensure cannot claim twice
	if qm.claim_reward("quest_scenic_explore"):
		push_error("Quest reward claimed twice!")
		quit(1)
		return

	# 4. Verify collect quest auto-completes with InventoryManager
	if not qm.accept_quest("quest_turnip_harvest"):
		push_error("Failed to accept quest_turnip_harvest")
		quit(1)
		return
	var inv: Node = root.get_node("InventoryManager")
	inv.add_item("turnip", 2)
	await process_frame
	if qm.get_status("quest_turnip_harvest") != 2:
		push_error("quest_turnip_harvest did not auto-complete after adding 2 turnips")
		quit(1)
		return
	if not qm.claim_reward("quest_turnip_harvest"):
		push_error("Failed to claim quest_turnip_harvest")
		quit(1)
		return
	if inv.get_item_count("turnip") != 0:
		push_error("Expected turnips to be consumed on claim, remaining: %d" % inv.get_item_count("turnip"))
		quit(1)
		return

	print("MILESTONE_F4_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
