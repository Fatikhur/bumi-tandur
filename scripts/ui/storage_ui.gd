class_name StorageUI
extends CanvasLayer
## Two-grid Chest <-> Bag transfer UI with arrow-key and mouse support.

signal opened
signal closed

const ITEMS_TEX_PATH: String = "res://assets/items/items_placeholder.png"
const ICON_SIZE: int = 16
const COLS: int = 8

@onready var panel: PanelContainer = $Center/Panel
@onready var chest_grid: GridContainer = $Center/Panel/Margin/VBox/ChestGridCenter/ChestGrid
@onready var bag_grid: GridContainer = $Center/Panel/Margin/VBox/BagGridCenter/BagGrid
@onready var info_label: Label = $Center/Panel/Margin/VBox/InfoLabel

var _items_tex: Texture2D
var _chest_panels: Array[PanelContainer] = []
var _bag_panels: Array[PanelContainer] = []
var _cursor_in_chest: bool = false
var _cursor_index: int = 0


func _ready() -> void:
	add_to_group("storage_ui")
	layer = 8
	if ResourceLoader.exists(ITEMS_TEX_PATH):
		_items_tex = load(ITEMS_TEX_PATH) as Texture2D

	panel.visible = false
	_build_grids()

	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.inventory_changed.connect(_refresh)
		inv.storage_changed.connect(_refresh)


func is_open() -> bool:
	return panel.visible


func open() -> void:
	panel.visible = true
	_cursor_in_chest = false
	_cursor_index = 0
	_refresh()
	opened.emit()


func close() -> void:
	if not panel.visible:
		return
	panel.visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return

	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("toggle_inventory"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_move_cursor(-1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_move_cursor(1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_move_cursor(0, -1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_move_cursor(0, 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_transfer_current()
		get_viewport().set_input_as_handled()


func _move_cursor(dx: int, dy: int) -> void:
	var col: int = (_cursor_index % COLS + dx + COLS) % COLS
	var row: int = _cursor_index / COLS + dy

	if row < 0:
		_cursor_in_chest = not _cursor_in_chest
		row = 1
	elif row > 1:
		_cursor_in_chest = not _cursor_in_chest
		row = 0

	_cursor_index = row * COLS + col
	_refresh()


func _transfer_current() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.transfer_slot(not _cursor_in_chest, _cursor_index)


func _build_grids() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var chest_count: int = inv.STORAGE_SLOT_COUNT if inv != null else 16
	var bag_count: int = inv.SLOT_COUNT if inv != null else 16

	for i in range(chest_count):
		var slot_ui := _create_slot(true, i)
		chest_grid.add_child(slot_ui)
		_chest_panels.append(slot_ui)

	for i in range(bag_count):
		var slot_ui := _create_slot(false, i)
		bag_grid.add_child(slot_ui)
		_bag_panels.append(slot_ui)


func _create_slot(is_chest: bool, idx: int) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(24, 24)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.14, 0.11, 0.92)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.55, 0.45, 0.32, 1.0)
	style.corner_radius_top_left = 2
	style.corner_radius_top_right = 2
	style.corner_radius_bottom_right = 2
	style.corner_radius_bottom_left = 2
	slot.add_theme_stylebox_override("panel", style)

	var root := Control.new()
	root.name = "SlotRoot"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(root)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 3
	icon.offset_top = 3
	icon.offset_right = -3
	icon.offset_bottom = -3
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon)

	var qty := Label.new()
	qty.name = "Qty"
	qty.add_theme_font_size_override("font_size", 8)
	qty.add_theme_color_override("font_color", Color(1.0, 0.98, 0.9, 1.0))
	qty.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	qty.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	qty.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	qty.offset_right = -2
	root.add_child(qty)

	slot.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_cursor_in_chest = is_chest
			_cursor_index = idx
			_transfer_current()
	)
	return slot


func _refresh() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return

	for i in range(_chest_panels.size()):
		var selected: bool = _cursor_in_chest and i == _cursor_index
		_update_slot_panel(_chest_panels[i], inv.storage_slots[i], inv, selected)

	for i in range(_bag_panels.size()):
		var selected: bool = (not _cursor_in_chest) and i == _cursor_index
		_update_slot_panel(_bag_panels[i], inv.slots[i], inv, selected)

	var active_slots: Array[Dictionary] = inv.storage_slots if _cursor_in_chest else inv.slots
	var slot_data: Dictionary = active_slots[_cursor_index]
	if slot_data["item_id"].is_empty():
		info_label.text = "Panah: pilih  |  [E/Enter] Pindah  |  [Esc] Tutup"
	else:
		var item_data = inv.get_item_data(slot_data["item_id"])
		var name_str: String = item_data.item_name if item_data != null else slot_data["item_id"]
		info_label.text = "%s (x%d) — [E/Enter] Pindah ke %s" % [
			name_str,
			slot_data["quantity"],
			"Tas" if _cursor_in_chest else "Peti",
		]


func _update_slot_panel(slot: PanelContainer, data: Dictionary, inv: Node, highlighted: bool) -> void:
	var style: StyleBoxFlat = slot.get_theme_stylebox("panel") as StyleBoxFlat
	if style != null:
		style.border_color = Color(0.96, 0.82, 0.36, 1.0) if highlighted else Color(0.55, 0.45, 0.32, 1.0)
		style.border_width_left = 2 if highlighted else 1
		style.border_width_top = 2 if highlighted else 1
		style.border_width_right = 2 if highlighted else 1
		style.border_width_bottom = 2 if highlighted else 1

	var icon: TextureRect = slot.get_node("SlotRoot/Icon") as TextureRect
	var qty: Label = slot.get_node("SlotRoot/Qty") as Label
	if data["item_id"].is_empty() or data["quantity"] <= 0:
		icon.texture = null
		qty.text = ""
		return

	var item_data = inv.get_item_data(data["item_id"])
	if item_data != null and _items_tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = _items_tex
		atlas.region = Rect2(item_data.icon_index * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
		icon.texture = atlas
	else:
		icon.texture = null

	qty.text = str(data["quantity"]) if data["quantity"] > 1 else ""
