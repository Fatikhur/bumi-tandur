extends SceneTree
## Headless verification for Milestone F6 — Monster System.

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

	# 1. Enter DungeonWorld and verify monsters spawned
	await main.change_world("res://scenes/world/dungeon_world.tscn", "FromScenicSpawn")
	await process_frame

	var dungeon: Node = main.get_node_or_null("WorldContainer/DungeonWorld")
	if dungeon == null:
		push_error("DungeonWorld failed to load")
		quit(1)
		return

	var slime: CharacterBody2D = dungeon.get_node_or_null("Monsters/Slime_1")
	if slime == null or slime.health == null:
		push_error("Slime_1 missing in DungeonWorld")
		quit(1)
		return

	# 2. Move player close to Slime_1 and verify Slime chases/attacks player
	var player: CharacterBody2D = main.get_node("Player")
	var combat: Node = player.get_combat()
	player.global_position = slime.global_position + Vector2(0, -10)
	await physics_frame
	await physics_frame
	slime._physics_process(0.05)
	await physics_frame
	await physics_frame
	if combat.health.current_hp >= 100:
		push_error("Expected Slime_1 attack to damage player (hp=%d)" % combat.health.current_hp)
		quit(1)
		return

	# 3. Player defeats Slime_1 -> drops slime_gel -> pickup adds to InventoryManager
	player.facing_direction = Vector2.DOWN
	player.global_position = slime.global_position + Vector2(0, -14)
	slime._knockback_vel = Vector2.ZERO
	await physics_frame
	combat._cooldown_timer = 0.0
	combat.try_attack()
	await physics_frame
	await create_timer(0.35).timeout
	slime.global_position = player.global_position + Vector2(0, 14)
	slime._knockback_vel = Vector2.ZERO
	slime.hurtbox._invuln_timer = 0.0
	await physics_frame
	combat._cooldown_timer = 0.0
	combat.try_attack()
	await physics_frame
	await process_frame

	if is_instance_valid(slime) and slime.health.current_hp > 0:
		push_error("Slime_1 was not defeated after 2 sword hits (hp=%d)" % slime.health.current_hp)
		quit(1)
		return

	# Verify LootDrop spawned and pickup works
	var inv: Node = root.get_node("InventoryManager")
	var drops := []
	for c in dungeon.get_node("Monsters").get_children():
		if c is Area2D and "item_id" in c:
			drops.append(c)
	if drops.is_empty():
		push_error("No LootDrop spawned after Slime_1 defeat")
		quit(1)
		return
	drops[0]._on_body_entered(player)
	await process_frame
	if inv.get_item_count("slime_gel") < 1:
		push_error("slime_gel was not added to InventoryManager on pickup")
		quit(1)
		return

	print("MILESTONE_F6_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
