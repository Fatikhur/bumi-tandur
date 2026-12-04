extends SceneTree

func _init() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var packed: PackedScene = load("res://scenes/ui/title_screen.tscn") as PackedScene
	assert(packed != null, "TitleScreen scene should load")
	var ts: Control = packed.instantiate() as Control
	root.add_child(ts)
	await process_frame
	await process_frame

	assert(ts.bg_rect != null and ts.bg_rect.texture != null, "Title background texture should be loaded")
	assert(ts.title_label != null and ts.title_label.text == "Bumi Tandur", "Title label should display Bumi Tandur")
	assert(ts.selection_glow != null and ts.selection_glow.texture != null, "Golden selection glow texture should be created")
	assert(ts._menu_buttons.size() == 5, "TitleScreen should have 5 menu buttons")

	# Test keyboard navigation & controls overlay
	ts._move_selection(1)
	ts._open_controls()
	await process_frame
	assert(ts.controls_overlay.visible, "Controls overlay should open")
	ts._close_controls()
	await create_timer(0.2).timeout
	assert(not ts.controls_overlay.visible, "Controls overlay should close")

	print("TITLE_SCREEN_TEST_PASSED")
	quit(0)
