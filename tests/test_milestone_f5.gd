extends SceneTree
## Headless verification for Milestone F5 — Combat Foundation.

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

	var inv: Node = root.get_node("InventoryManager")
	if not inv.has_item("wooden_sword", 1):
		push_error("Player does not have wooden_sword starter item")
		quit(1)
		return

	var player: Node2D = main.get_node("Player")
	var combat: Node = player.get_combat()
	var hud: Node = main.get_node("FarmingHUD")
	if combat == null or combat.health == null:
		push_error("PlayerCombat or HealthComponent missing")
		quit(1)
		return
	if hud.hp_label.text != "HP 100/100":
		push_error("Unexpected initial HP label: %s" % hud.hp_label.text)
		quit(1)
		return

	# 1. Create a dummy enemy target with HealthComponent + Hurtbox
	var dummy := Node2D.new()
	dummy.global_position = player.global_position + Vector2(0, 14)
	var d_health := HealthComponentScript.new()
	d_health.max_hp = 40
	dummy.add_child(d_health)
	var d_hurt := HurtboxScript.new()
	d_hurt.team = "enemy"
	d_hurt.health_component = d_health
	var d_col := CollisionShape2D.new()
	var d_shape := RectangleShape2D.new()
	d_shape.size = Vector2(16, 16)
	d_col.shape = d_shape
	d_hurt.add_child(d_col)
	dummy.add_child(d_hurt)
	main.add_child(dummy)
	await physics_frame
	await physics_frame

	# 2. Player attacks downward toward dummy -> dummy takes 20 damage
	player.facing_direction = Vector2.DOWN
	var attacked: bool = combat.try_attack()
	await physics_frame
	if not attacked:
		push_error("Player try_attack failed")
		quit(1)
		return
	if d_health.current_hp != 20:
		push_error("Expected dummy HP 20 after 1 sword swing, got %d" % d_health.current_hp)
		quit(1)
		return

	# 3. Player takes damage -> HUD updates -> invulnerability blocks immediate second hit
	var hit1: bool = combat.hurtbox.receive_hit(35, Vector2.UP, 60.0, dummy)
	if not hit1 or combat.health.current_hp != 65:
		push_error("Player hurtbox damage failed (hp=%d)" % combat.health.current_hp)
		quit(1)
		return
	if hud.hp_label.text != "HP 65/100":
		push_error("HUD HP label did not update: %s" % hud.hp_label.text)
		quit(1)
		return
	if combat.hurtbox.receive_hit(35, Vector2.UP, 60.0, dummy):
		push_error("Invulnerability frame did not block immediate second hit")
		quit(1)
		return

	# 4. Defeat flow -> heals back to 100 and transitions to HouseInterior
	combat.hurtbox._invuln_timer = 0.0
	combat.hurtbox.receive_hit(100, Vector2.UP, 0.0, dummy)
	await create_timer(0.45).timeout
	if combat.health.current_hp != 100:
		push_error("Player HP did not reset to 100 after defeat")
		quit(1)
		return
	if main.get_node_or_null("WorldContainer/HouseInterior") == null:
		push_error("Player did not respawn in HouseInterior on defeat")
		quit(1)
		return
	if player.global_position != Vector2(112, 120):
		push_error("Player did not spawn at InsideSpawn (pos=%s)" % str(player.global_position))
		quit(1)
		return

	print("MILESTONE_F5_TEST_PASSED")
	main.queue_free()
	await process_frame
	quit(0)
