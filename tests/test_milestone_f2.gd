extends SceneTree
## Headless verification for Milestone F2 — Village & Market District.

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

	# Transition to VillageWorld via FromFarmSpawn
	await main.change_world("res://scenes/world/village_world.tscn", "FromFarmSpawn")
	await process_frame

	var world: Node = main.get_node_or_null("WorldContainer/VillageWorld")
	if world == null:
		push_error("VillageWorld did not load")
		quit(1)
		return

	# 1. Verify expanded tilemap size (38x24)
	var ground: TileMapLayer = world.get_node_or_null("GroundLayer")
	if ground == null or ground.get_used_rect().size != Vector2i(38, 24):
		push_error("Unexpected GroundLayer size: %s" % str(ground.get_used_rect().size if ground else null))
		quit(1)
		return

	# 2. Verify Plaza, Market District, and Guild Hall props
	var required_props := [
		"BuildingsAndProps/PlazaFountain",
		"BuildingsAndProps/SeedStall",
		"BuildingsAndProps/GeneralStall",
		"BuildingsAndProps/BlacksmithStall",
		"BuildingsAndProps/GuildHall",
		"BuildingsAndProps/GuildBoard",
		"BuildingsAndProps/PakBudi",
		"BuildingsAndProps/BuSari",
		"BuildingsAndProps/MbakRina",
		"BuildingsAndProps/MasAgung",
		"FarmPortal",
		"ScenicPortal",
		"FromFarmSpawn",
		"FromScenicSpawn",
	]
	for p in required_props:
		if world.get_node_or_null(p) == null:
			push_error("Missing node in VillageWorld: %s" % p)
			quit(1)
			return

	# 3. Verify MinimapUI tracks all 4 NPCs
	var minimap: Node = main.get_node_or_null("MinimapUI")
	if minimap == null or minimap._npc_dots.size() != 4:
		push_error("MinimapUI expected 4 NPC dots, got %d" % (minimap._npc_dots.size() if minimap else -1))
		quit(1)
		return

	# 4. Verify Pak Budi shop (category filter = [1] Seeds) & Mbak Rina shop (all)
	var player: Node2D = main.get_node_or_null("Player")
	var pak_budi: Node = world.get_node("BuildingsAndProps/PakBudi")
	var mbak_rina: Node = world.get_node("BuildingsAndProps/MbakRina")
	var shop_ui: Node = get_first_node_in_group("shop_ui")
	if shop_ui == null:
		push_error("ShopUI not found")
		quit(1)
		return

	pak_budi.talk_to(player)
	await process_frame
	if not shop_ui.is_open():
		push_error("ShopUI failed to open for Pak Budi")
		quit(1)
		return
	if shop_ui.title_label.text != "Toko Pak Budi":
		push_error("Unexpected ShopUI title: %s" % shop_ui.title_label.text)
		quit(1)
		return
	shop_ui.close()
	await process_frame

	mbak_rina.talk_to(player)
	await process_frame
	if not shop_ui.is_open() or shop_ui.title_label.text != "Toko Mbak Rina":
		push_error("ShopUI failed for Mbak Rina")
		quit(1)
		return
	shop_ui.close()
	await process_frame

	# 5. Verify EconomyManager transaction
	var econ: Node = root.get_node("EconomyManager")
	var money_before: int = econ.money
	if not econ.buy_item("turnip_seed", 1):
		push_error("EconomyManager.buy_item failed")
		quit(1)
		return
	if econ.money >= money_before:
		push_error("Money did not decrease after buying turnip_seed")
		quit(1)
		return

	# 6. Verify ScenicPortal transition still works
	await main.change_world("res://scenes/world/scenic_world.tscn", "FromVillageSpawn")
	await process_frame
	if main.get_node_or_null("WorldContainer/ScenicWorld") == null:
		push_error("Failed to transition from VillageWorld to ScenicWorld")
		quit(1)
		return

	print("MILESTONE_F2_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
