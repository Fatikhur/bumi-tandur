class_name InventoryUI
extends CanvasLayer
## Displays the 6-slot Hotbar at the bottom and a toggleable, keyboard-navigable 8x2 Bag.

signal bag_opened
signal bag_closed

const ITEMS_TEX_PATH: String = "res://assets/items/items_placeholder.png"
const ICON_SIZE: int = 16
const BAG_COLUMNS: int = 8

@onready var hotbar_container: HBoxContainer = $HotbarAnchor/HotbarPanel/Margin/HBox
@onready var bag_panel: PanelContainer = $BagCenter/BagPanel
@onready var bag_grid: GridContainer = $BagCenter/BagPanel/Margin/VBox/GridCenter/Grid
@onready var item_title_label: Label = $BagCenter/BagPanel/Margin/VBox/InfoBox/InfoMargin/InfoVBox/ItemTitle
@onready var item_desc_label: Label = $BagCenter/BagPanel/Margin/VBox/InfoBox/InfoMargin/InfoVBox/ItemDesc

var _items_tex: Texture2D
var _hotbar_slots: Array[PanelContainer] = []
var _bag_slots: Array[PanelContainer] = []
var _selected_bag_index: int = 0


func _ready() -> void:
	layer = 5
	if ResourceLoader.exists(ITEMS_TEX_PATH):
		_items_tex = load(ITEMS_TEX_PATH) as Texture2D

	bag_panel.visible = false
	_build_hotbar_slots()
	_build_bag_slots()

	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.inventory_changed.connect(_refresh_all)
		inv.hotbar_selection_changed.connect(_on_hotbar_selection_changed)
	_refresh_all()


func is_bag_open() -> bool:
	return bag_panel.visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		_set_bag_open(not bag_panel.visible)
		get_viewport().set_input_as_handled()
		return

	if not bag_panel.visible:
		return

	if event.is_action_pressed("ui_cancel"):
		_set_bag_open(false)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_move_bag_cursor(-1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_move_bag_cursor(1, 0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_move_bag_cursor(0, -1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_move_bag_cursor(0, 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_activate_selected_bag_slot()
		get_viewport().set_input_as_handled()


func _set_bag_open(open: bool) -> void:
	bag_panel.visible = open
	if open:
		var inv: Node = get_node_or_null("/root/InventoryManager")
		if inv != null:
			_selected_bag_index = inv.selected_hotbar_index
		_refresh_all()
		bag_opened.emit()
	else:
		bag_closed.emit()


func _move_bag_cursor(dx: int, dy: int) -> void:
	var total: int = _bag_slots.size()
	if total <= 0:
		return
	var rows: int = ceili(float(total) / float(BAG_COLUMNS))
	var col: int = (_selected_bag_index % BAG_COLUMNS + dx + BAG_COLUMNS) % BAG_COLUMNS
	var row: int = (_selected_bag_index / BAG_COLUMNS + dy + rows) % rows
	var next_idx: int = row * BAG_COLUMNS + col
	if next_idx < total:
		_selected_bag_index = next_idx
		_refresh_all()


func _activate_selected_bag_slot() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null or _selected_bag_index < 0 or _selected_bag_index >= inv.slots.size():
		return
	if _selected_bag_index < inv.HOTBAR_SIZE:
		inv.select_hotbar_slot(_selected_bag_index)
	else:
		inv.swap_slots(_selected_bag_index, inv.selected_hotbar_index)
	_set_bag_open(false)


func _build_hotbar_slots() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var count: int = inv.HOTBAR_SIZE if inv != null else 6
	for i in range(count):
		var slot_ui := _create_slot_panel(i, str(i + 1), true)
		hotbar_container.add_child(slot_ui)
		_hotbar_slots.append(slot_ui)


func _build_bag_slots() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	var count: int = inv.SLOT_COUNT if inv != null else 16
	for i in range(count):
		var slot_ui := _create_slot_panel(i, "", false)
		bag_grid.add_child(slot_ui)
		_bag_slots.append(slot_ui)


func _create_slot_panel(slot_idx: int, key_hint: String, is_hotbar: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(28, 28)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.84, 0.62, 0.96)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.68, 0.45, 0.24, 1.0)
	style.corner_radius_top_left = 2
	style.corner_radius_top_right = 2
	style.corner_radius_bottom_right = 2
	style.corner_radius_bottom_left = 2
	panel.add_theme_stylebox_override("panel", style)

	var root := Control.new()
	root.name = "SlotRoot"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(root)

	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 4
	icon.offset_top = 4
	icon.offset_right = -4
	icon.offset_bottom = -4
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icon)

	if not key_hint.is_empty():
		var key_lbl := Label.new()
		key_lbl.text = key_hint
		key_lbl.add_theme_font_size_override("font_size", 7)
		key_lbl.add_theme_color_override("font_color", Color(0.38, 0.22, 0.1, 0.9))
		key_lbl.position = Vector2(2, 0)
		key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(key_lbl)

	var qty_lbl := Label.new()
	qty_lbl.name = "Qty"
	qty_lbl.add_theme_font_size_override("font_size", 8)
	qty_lbl.add_theme_color_override("font_color", Color(0.2, 0.1, 0.04, 1.0))
	qty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	qty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	qty_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	qty_lbl.offset_right = -2
	qty_lbl.offset_bottom = 0
	qty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(qty_lbl)

	panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if is_hotbar:
				var inv_node: Node = get_node_or_null("/root/InventoryManager")
				if inv_node != null:
					inv_node.select_hotbar_slot(slot_idx)
			else:
				_selected_bag_index = slot_idx
				_refresh_all()
	)

	return panel


func _on_hotbar_selection_changed(_index: int) -> void:
	_refresh_all()


func _refresh_all() -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return

	for i in range(_hotbar_slots.size()):
		var is_selected: bool = (i == inv.selected_hotbar_index)
		_update_slot_visual(_hotbar_slots[i], inv.slots[i], inv, is_selected)

	for i in range(_bag_slots.size()):
		var is_selected: bool = (i == _selected_bag_index)
		_update_slot_visual(_bag_slots[i], inv.slots[i], inv, is_selected)

	_update_bag_info(_selected_bag_index)


func _update_slot_visual(panel: PanelContainer, slot_data: Dictionary, inv: Node, highlighted: bool) -> void:
	var style: StyleBoxFlat = panel.get_theme_stylebox("panel") as StyleBoxFlat
	if style != null:
		style.border_color = Color(0.86, 0.2, 0.14, 1.0) if highlighted else Color(0.68, 0.45, 0.24, 1.0)
		style.border_width_left = 2 if highlighted else 1
		style.border_width_top = 2 if highlighted else 1
		style.border_width_right = 2 if highlighted else 1
		style.border_width_bottom = 2 if highlighted else 1

	var icon: TextureRect = panel.get_node("SlotRoot/Icon") as TextureRect
	var qty_lbl: Label = panel.get_node("SlotRoot/Qty") as Label

	var item_id: String = slot_data["item_id"]
	var qty: int = slot_data["quantity"]
	if item_id.is_empty() or qty <= 0:
		icon.texture = null
		qty_lbl.text = ""
		return

	var item_data = inv.get_item_data(item_id)
	if item_data != null and item_data.icon_texture != null:
		icon.texture = item_data.icon_texture
	elif item_data != null and _items_tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = _items_tex
		atlas.region = Rect2(item_data.icon_index * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
		icon.texture = atlas
	else:
		icon.texture = null

	qty_lbl.text = str(qty) if qty > 1 else ""


func _update_bag_info(slot_idx: int) -> void:
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null or slot_idx < 0 or slot_idx >= inv.slots.size():
		item_title_label.text = "Pilih Item"
		item_desc_label.text = "Gunakan Panah untuk memilih, [E/Enter] untuk pakai."
		return

	var slot_data: Dictionary = inv.slots[slot_idx]
	if slot_data["item_id"].is_empty():
		item_title_label.text = "Slot %d (Kosong)" % (slot_idx + 1)
		item_desc_label.text = "Panah: pindah slot  |  [E/Enter]: pilih ke Hotbar"
		return

	var item_data = inv.get_item_data(slot_data["item_id"])
	if item_data == null:
		item_title_label.text = ""
		item_desc_label.text = ""
		return

	item_title_label.text = "%s (x%d)" % [item_data.item_name, slot_data["quantity"]]
	item_desc_label.text = "%s  •  [E/Enter] Pakai" % item_data.description
