extends SceneTree
## Headless verification for Milestone F3 — Scenic Area: River & Waterfall.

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

	# 1. Transition to ScenicWorld from VillageWorld
	await main.change_world("res://scenes/world/scenic_world.tscn", "FromVillageSpawn")
	await process_frame

	var world: Node = main.get_node_or_null("WorldContainer/ScenicWorld")
	if world == null:
		push_error("ScenicWorld did not load")
		quit(1)
		return

	# 2. Verify tilemap size (32x22)
	var ground: TileMapLayer = world.get_node_or_null("GroundLayer")
	if ground == null or ground.get_used_rect().size != Vector2i(32, 22):
		push_error("Unexpected GroundLayer size: %s" % str(ground.get_used_rect().size if ground else null))
		quit(1)
		return

	# 3. Verify required props, bridge, fishing spot, and portals
	var required_nodes := [
		"WoodenBridge",
		"WoodenBridge/BridgeRailLeft",
		"WoodenBridge/BridgeRailRight",
		"Props/WaterfallCliff",
		"Props/ScenicBench",
		"Props/ScenicSign",
		"Props/CaveSign",
		"RiverFishingSpot",
		"VillagePortal",
		"DungeonPortal",
		"FromVillageSpawn",
		"FromDungeonSpawn",
	]
	for n in required_nodes:
		if world.get_node_or_null(n) == null:
			push_error("Missing node in ScenicWorld: %s" % n)
			quit(1)
			return

	# 4. Verify FishingSpot reuse & water_rect
	var fish_spot: Node = world.get_node("RiverFishingSpot")
	if fish_spot.water_rect != Rect2(104, 72, 144, 80):
		push_error("Unexpected RiverFishingSpot water_rect: %s" % str(fish_spot.water_rect))
		quit(1)
		return
	var caught: String = fish_spot.roll_catch()
	if not (caught in ["fish_nila", "fish_lele", "fish_mas"]):
		push_error("Unexpected roll_catch result: %s" % caught)
		quit(1)
		return

	# 5. Verify waterfall animation advances
	var wf_sprite: Sprite2D = world.get_node("Props/WaterfallCliff/Sprite2D")
	var rect_before: Rect2 = wf_sprite.region_rect
	world._process(0.30)
	if wf_sprite.region_rect == rect_before:
		push_error("Waterfall animation did not advance frame")
		quit(1)
		return

	# 6. Verify portal transitions to DungeonWorld and back to VillageWorld
	await main.change_world("res://scenes/world/dungeon_world.tscn", "FromScenicSpawn")
	await process_frame
	if main.get_node_or_null("WorldContainer/DungeonWorld") == null:
		push_error("Failed to transition ScenicWorld -> DungeonWorld")
		quit(1)
		return

	await main.change_world("res://scenes/world/village_world.tscn", "FromScenicSpawn")
	await process_frame
	if main.get_node_or_null("WorldContainer/VillageWorld") == null:
		push_error("Failed to transition back to VillageWorld")
		quit(1)
		return

	print("MILESTONE_F3_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
