extends SceneTree
## Headless verification for Milestone F7 — Cave & Dungeon.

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

	# 1. Enter DungeonWorld
	await main.change_world("res://scenes/world/dungeon_world.tscn", "FromScenicSpawn")
	await process_frame

	var dungeon: Node = main.get_node_or_null("WorldContainer/DungeonWorld")
	if dungeon == null:
		push_error("DungeonWorld failed to load")
		quit(1)
		return

	# 2. Verify 44x28 tilemap & doorways
	var ground: TileMapLayer = dungeon.get_node_or_null("GroundLayer")
	var boundary: TileMapLayer = dungeon.get_node_or_null("BoundaryLayer")
	if ground == null or ground.get_used_rect().size != Vector2i(44, 28):
		push_error("Unexpected DungeonWorld size: %s" % str(ground.get_used_rect().size if ground else null))
		quit(1)
		return
	if boundary.get_cell_source_id(Vector2i(12, 13)) != -1 or boundary.get_cell_source_id(Vector2i(29, 13)) != -1:
		push_error("Doorways between rooms are blocked!")
		quit(1)
		return

	# 3. Verify 5 monsters & 2 treasure chests
	var monsters := dungeon.get_node("Monsters").get_children()
	if monsters.size() != 5:
		push_error("Expected 5 monsters in DungeonWorld, got %d" % monsters.size())
		quit(1)
		return

	var chest1: Area2D = dungeon.get_node_or_null("Props/Chest_1/Interactable")
	var chest2: Area2D = dungeon.get_node_or_null("Props/Chest_2/Interactable")
	if chest1 == null or chest2 == null:
		push_error("Missing DungeonChest in DungeonWorld")
		quit(1)
		return

	# 4. Open Chest_1 once -> grants +80 G & +3 corn_seed, cannot open twice
	var econ: Node = root.get_node("EconomyManager")
	var inv: Node = root.get_node("InventoryManager")
	var money_before: int = econ.money
	var corn_before: int = inv.get_item_count("corn_seed")
	chest1._on_interact(main.get_node("Player"))
	await process_frame
	if econ.money != money_before + 80 or inv.get_item_count("corn_seed") != corn_before + 3:
		push_error("Chest_1 did not grant expected rewards")
		quit(1)
		return
	if chest1.can_interact(main.get_node("Player")):
		push_error("Chest_1 should not be interactable after opening")
		quit(1)
		return

	# Close MessageBox opened by chest
	if main.message_box != null and main.message_box.is_open():
		main.message_box.close()
		await process_frame

	# 5. Verify exit portal back to ScenicWorld
	await main.change_world("res://scenes/world/scenic_world.tscn", "FromDungeonSpawn")
	await process_frame
	if main.get_node_or_null("WorldContainer/ScenicWorld") == null:
		push_error("Failed to return from DungeonWorld to ScenicWorld")
		quit(1)
		return

	print("MILESTONE_F7_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
