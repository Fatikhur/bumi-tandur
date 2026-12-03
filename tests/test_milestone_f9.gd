extends SceneTree
## Headless verification for Milestone F9 — Fantasy Tools & Equipment.

const MAIN_SCENE_PATH := "res://scenes/main/main.tscn"
const HealthComponentScript := preload("res://scripts/combat/health_component.gd")
const HurtboxScript := preload("res://scripts/combat/hurtbox.gd")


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

	var inv: Node = root.get_node("InventoryManager")
	var econ: Node = root.get_node("EconomyManager")
	for id in ["fantasy_pickaxe", "iron_sword", "cave_crystal", "magic_dust", "health_potion", "wooden_sword"]:
		var d = inv.get_item_data(id)
		if d == null or d.icon_texture == null:
			push_error("Missing item or icon_texture for: %s" % id)
			quit(1)
			return

	# 1. Verify Mas Agung Blacksmith Shop in MarketWorld
	await main.change_world("res://scenes/world/market_world.tscn", "FromResidentialSpawn")
	await process_frame
	var market: Node = main.get_node("WorldContainer/MarketWorld")
	var mas_agung: Node = market.get_node("BuildingsAndProps/MasAgung")
	var player: Node2D = main.get_node("Player")
	var shop_ui: Node = get_first_node_in_group("shop_ui")
	mas_agung.talk_to(player)
	await process_frame
	if not shop_ui.is_open() or shop_ui.title_label.text != "Toko Mas Agung":
		push_error("Mas Agung did not open Blacksmith ShopUI")
		quit(1)
		return
	shop_ui.close()
	await process_frame

	econ.add_money(200)
	if not econ.buy_item("fantasy_pickaxe", 1) or not econ.buy_item("iron_sword", 1):
		push_error("Failed to buy fantasy_pickaxe or iron_sword")
		quit(1)
		return

	# 2. Verify MiningNode in DungeonWorld (requires selecting fantasy_pickaxe)
	var idx_pick: int = -1
	for i in range(inv.slots.size()):
		if inv.slots[i]["item_id"] == "fantasy_pickaxe":
			idx_pick = i
			break
	if idx_pick >= inv.HOTBAR_SIZE:
		inv.swap_slots(0, idx_pick)
		inv.select_hotbar_slot(0)
	elif idx_pick >= 0:
		inv.select_hotbar_slot(idx_pick)

	await main.change_world("res://scenes/world/dungeon_world.tscn", "FromScenicSpawn")
	await process_frame
	var dungeon: Node = main.get_node("WorldContainer/DungeonWorld")
	var mine1: Area2D = dungeon.get_node("Props/Mining_1/Interactable")
	mine1._on_interact(player)
	await process_frame
	if inv.get_item_count("cave_crystal") < 1:
		push_error("Mining_1 did not yield cave_crystal")
		quit(1)
		return
	if main.message_box != null and main.message_box.is_open():
		main.message_box.close()
		await process_frame

	# 3. Verify iron_sword deals 35 damage when equipped in hotbar
	# Place iron_sword in slot 0 or select its slot
	for idx in range(inv.HOTBAR_SIZE):
		if inv.slots[idx]["item_id"] == "iron_sword":
			inv.select_hotbar_slot(idx)
			break
	if inv.get_selected_hotbar_item().get("item_id", "") != "iron_sword":
		inv.swap_slots(0, 7) # move from bag slot 7 if needed
		inv.select_hotbar_slot(0)
	# Ensure iron_sword is selected
	var idx_iron: int = -1
	for i in range(inv.slots.size()):
		if inv.slots[i]["item_id"] == "iron_sword":
			idx_iron = i
			break
	if idx_iron >= inv.HOTBAR_SIZE:
		inv.swap_slots(0, idx_iron)
		inv.select_hotbar_slot(0)
	elif idx_iron >= 0:
		inv.select_hotbar_slot(idx_iron)

	var combat: Node = player.get_combat()
	if combat._get_equipped_weapon_damage() != 35:
		push_error("Expected iron_sword damage 35, got %d" % combat._get_equipped_weapon_damage())
		quit(1)
		return

	# 4. Verify health_potion heals +50 HP
	combat.health.take_damage(60, null)
	inv.add_item("health_potion", 1)
	var idx_pot: int = -1
	for i in range(inv.slots.size()):
		if inv.slots[i]["item_id"] == "health_potion":
			idx_pot = i
			break
	if idx_pot >= inv.HOTBAR_SIZE:
		inv.swap_slots(1, idx_pot)
		inv.select_hotbar_slot(1)
	else:
		inv.select_hotbar_slot(idx_pot)
	if not combat._try_use_consumable():
		push_error("health_potion failed to heal player")
		quit(1)
		return
	if combat.health.current_hp != 90:
		push_error("Expected HP 90 after +50 heal from 40, got %d" % combat.health.current_hp)
		quit(1)
		return

	print("MILESTONE_F9_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
