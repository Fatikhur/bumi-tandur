extends SceneTree
## Verification test for the upgraded Fantasy Adventurer Guild (exterior + interior).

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

	var player: Node2D = main.get_node("Player")
	var interactor: Node = player.get_interactor()

	# 1. Verify GuildDistrictWorld exterior
	await main.change_world("res://scenes/world/guild_district_world.tscn", "FromPlazaSpawn")
	await process_frame
	var dist: Node = main.get_node_or_null("WorldContainer/GuildDistrictWorld")
	var hall_sprite: Sprite2D = dist.get_node_or_null("BuildingsAndProps/GuildHall/Sprite2D") as Sprite2D
	if hall_sprite == null or hall_sprite.texture == null or hall_sprite.texture.get_size() != Vector2(144, 112):
		push_error("GuildHall exterior texture missing or wrong size")
		quit(1)
		return
	if dist.get_node_or_null("BuildingsAndProps/GuildBrazier_Left/AmbientLight") == null:
		push_error("GuildDistrictWorld missing entrance brazier ambient light")
		quit(1)
		return
	var north_cave: Node = dist.get_node_or_null("DungeonGate")
	if north_cave == null or north_cave.get_node_or_null("TunnelInterior") == null or north_cave.get_node_or_null("CliffArchOverhead") == null:
		push_error("GuildDistrictWorld missing North CaveEntrance layers")
		quit(1)
		return

	# 1b. Verify ScenicWorld East CaveEntrance
	await main.change_world("res://scenes/world/scenic_world.tscn", "FromVillageSpawn")
	await process_frame
	var scenic: Node = main.get_node_or_null("WorldContainer/ScenicWorld")
	var east_cave: Node = scenic.get_node_or_null("DungeonGate") if scenic != null else null
	if east_cave == null or east_cave.get_node_or_null("TunnelInterior") == null or east_cave.get_node_or_null("CliffArchOverhead") == null or east_cave.get_node_or_null("RuneGlow") == null:
		push_error("ScenicWorld missing East CaveEntrance layers or glow")
		quit(1)
		return

	# 2. Verify GuildInterior grand hall
	await main.change_world("res://scenes/world/guild_interior.tscn", "FromVillageSpawn")
	await process_frame
	var interior: Node = main.get_node_or_null("WorldContainer/GuildInterior")
	if interior == null or not interior.has_meta("camera_bounds"):
		push_error("GuildInterior missing or missing camera_bounds meta")
		quit(1)
		return
	if interior.get_meta("camera_bounds") != Rect2i(0, 0, 448, 320):
		push_error("Unexpected GuildInterior camera_bounds: %s" % str(interior.get_meta("camera_bounds")))
		quit(1)
		return

	# Verify key furniture props & textures loaded
	var required_props: Array[String] = [
		"WallDecor/TrophyPlaque/Interactable",
		"Furniture/GuildDesk/Sprite2D",
		"Furniture/QuestBoard/Interactable",
		"Furniture/KaptenArya",
		"Furniture/ManaCrystal/Interactable",
		"Furniture/GrandFireplace/AmbientLight",
		"Furniture/TacticalMapTable/Interactable",
		"Furniture/AlchemyStation/Interactable",
		"Furniture/WeaponRack_1/Interactable",
		"Furniture/VaultChest/Interactable",
		"Furniture/BanquetTable_1/Interactable",
		"Furniture/KnightArmor_L/Interactable",
	]
	for p in required_props:
		if interior.get_node_or_null(p) == null:
			push_error("GuildInterior missing required node: %s" % p)
			quit(1)
			return

	# 3. Verify Mana Crystal heals player to full
	var combat: Node = player.get_combat()
	combat.health.take_damage(45, null)
	if combat.health.current_hp >= combat.health.max_hp:
		push_error("Expected player to be damaged before Mana Crystal test")
		quit(1)
		return
	var crystal_interact: Area2D = interior.get_node("Furniture/ManaCrystal/Interactable")
	crystal_interact.interact(interactor)
	await process_frame
	if combat.health.current_hp != combat.health.max_hp:
		push_error("Mana Crystal did not restore player HP! HP=%d" % combat.health.current_hp)
		quit(1)
		return
	if main.message_box != null and main.message_box.is_open():
		main.message_box.close()
		await process_frame

	# 4. Verify Rank Trophy plaque opens MessageBox with Adventurer Rank
	var trophy_interact: Area2D = interior.get_node("WallDecor/TrophyPlaque/Interactable")
	trophy_interact.interact(interactor)
	await process_frame
	if main.message_box == null or not main.message_box.is_open():
		push_error("TrophyPlaque did not open MessageBox")
		quit(1)
		return
	main.message_box.close()
	await process_frame

	print("FANTASY_GUILD_VERIFICATION_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
