class_name ShopUI
extends CanvasLayer
## Buy & Sell shop interface connected to EconomyManager and InventoryManager.

signal opened
signal closed

const ITEMS_TEX_PATH: String = "res://assets/items/items_placeholder.png"
const ICON_SIZE: int = 16

enum Mode { BUY = 0, SELL = 1 }

@onready var panel: PanelContainer = $Center/Panel
@onready var title_label: Label = $Center/Panel/Margin/VBox/Header/TitleLabel
@onready var money_label: Label = $Center/Panel/Margin/VBox/Header/MoneyLabel
@onready var buy_tab_btn: Button = $Center/Panel/Margin/VBox/Tabs/BuyTab
@onready var sell_tab_btn: Button = $Center/Panel/Margin/VBox/Tabs/SellTab
@onready var list_vbox: VBoxContainer = $Center/Panel/Margin/VBox/ListBox/ListMargin/ListVBox
@onready var feedback_label: Label = $Center/Panel/Margin/VBox/FeedbackLabel

var _items_tex: Texture2D
var _mode: int = Mode.BUY
var _entries: Array[Dictionary] = []
var _selected_index: int = 0
var _allowed_categories: Array[int] = []


func _ready() -> void:
	add_to_group("shop_ui")
	layer = 9
	if ResourceLoader.exists(ITEMS_TEX_PATH):
		_items_tex = load(ITEMS_TEX_PATH) as Texture2D

	panel.visible = false
	buy_tab_btn.pressed.connect(func() -> void: _set_mode(Mode.BUY))
	sell_tab_btn.pressed.connect(func() -> void: _set_mode(Mode.SELL))

	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ != null:
		econ.money_changed.connect(_on_money_changed)
		econ.transaction_completed.connect(_on_tx_ok)
		econ.transaction_failed.connect(_on_tx_fail)

	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv != null:
		inv.inventory_changed.connect(_refresh)


func is_open() -> bool:
	return panel.visible


func open(merchant_name: String = "Pak Budi", categories: Array[int] = []) -> void:
	title_label.text = "Toko %s" % merchant_name
	_allowed_categories = categories.duplicate()
	_mode = Mode.BUY
	_selected_index = 0
	feedback_label.add_theme_color_override("font_color", Color(0.28, 0.16, 0.06, 1))
	feedback_label.text = "Mode BELI aktif. Tekan [Tab] untuk pindah ke Mode JUAL."
	panel.visible = true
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

	if event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_inventory") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_set_mode(Mode.SELL if _mode == Mode.BUY else Mode.BUY)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		if not _entries.is_empty():
			_selected_index = (_selected_index - 1 + _entries.size()) % _entries.size()
			_refresh()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		if not _entries.is_empty():
			_selected_index = (_selected_index + 1) % _entries.size()
			_refresh()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_execute_selected()
		get_viewport().set_input_as_handled()


func _set_mode(new_mode: int) -> void:
	_mode = new_mode
	_selected_index = 0
	feedback_label.add_theme_color_override("font_color", Color(0.28, 0.16, 0.06, 1))
	feedback_label.text = "Mode %s aktif." % ("BELI" if _mode == Mode.BUY else "JUAL")
	_refresh()


func _execute_selected() -> void:
	if _entries.is_empty() or _selected_index < 0 or _selected_index >= _entries.size():
		return
	var econ: Node = get_node_or_null("/root/EconomyManager")
	if econ == null:
		return
	var item_id: String = _entries[_selected_index]["item_id"]
	if _mode == Mode.BUY:
		econ.buy_item(item_id, 1)
	else:
		econ.sell_item(item_id, 1)


func _refresh() -> void:
	var econ: Node = get_node_or_null("/root/EconomyManager")
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if econ != null:
		money_label.text = "Uang: %d G" % econ.money

	_style_tab_button(buy_tab_btn, _mode == Mode.BUY, "Beli (Buy)")
	_style_tab_button(sell_tab_btn, _mode == Mode.SELL, "Jual (Sell)")

	_entries.clear()
	if inv != null:
		for item_id in inv.get_all_item_ids():
			var data = inv.get_item_data(item_id)
			if data == null:
				continue
			var owned: int = inv.get_item_count(item_id)
			var cat_ok: bool = _allowed_categories.is_empty() or _allowed_categories.has(int(data.category))
			if _mode == Mode.BUY and data.buy_price > 0 and cat_ok:
				_entries.append({"item_id": item_id, "name": data.item_name, "price": data.buy_price, "owned": owned, "icon": data.icon_index, "icon_tex": data.icon_texture})
			elif _mode == Mode.SELL and data.sell_price > 0 and owned > 0:
				_entries.append({"item_id": item_id, "name": data.item_name, "price": data.sell_price, "owned": owned, "icon": data.icon_index, "icon_tex": data.icon_texture})

	if _entries.is_empty():
		_selected_index = 0
	else:
		_selected_index = clampi(_selected_index, 0, _entries.size() - 1)

	for child in list_vbox.get_children():
		child.queue_free()

	if _entries.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Tidak ada barang untuk dijual di tas." if _mode == Mode.SELL else "Stok toko kosong."
		empty_lbl.add_theme_font_size_override("font_size", 10)
		empty_lbl.add_theme_color_override("font_color", Color(0.36, 0.22, 0.1, 1))
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		list_vbox.add_child(empty_lbl)
		return

	for i in range(_entries.size()):
		list_vbox.add_child(_create_entry_row(i, _entries[i], i == _selected_index))


func _style_tab_button(btn: Button, is_active: bool, label_text: String) -> void:
	btn.disabled = false
	btn.text = ("▶ " + label_text) if is_active else label_text

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.76, 0.44, 0.16, 1.0) if is_active else Color(0.84, 0.72, 0.5, 0.75)
	style.border_width_left = 2 if is_active else 1
	style.border_width_top = 2 if is_active else 1
	style.border_width_right = 2 if is_active else 1
	style.border_width_bottom = 2 if is_active else 1
	style.border_color = Color(0.42, 0.18, 0.06, 1.0) if is_active else Color(0.58, 0.4, 0.22, 0.8)
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.corner_radius_bottom_right = 3
	style.corner_radius_bottom_left = 3

	for state in ["normal", "hover", "pressed"]:
		btn.add_theme_stylebox_override(state, style)
	btn.add_theme_color_override("font_color", Color(1.0, 0.96, 0.86, 1.0) if is_active else Color(0.36, 0.22, 0.1, 0.9))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.86, 1.0) if is_active else Color(0.24, 0.12, 0.04, 1.0))


func _create_entry_row(idx: int, entry: Dictionary, selected: bool) -> PanelContainer:
	var row := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.98, 0.9, 0.7, 0.98) if selected else Color(0.92, 0.81, 0.58, 0.88)
	style.border_width_left = 2 if selected else 1
	style.border_width_top = 2 if selected else 1
	style.border_width_right = 2 if selected else 1
	style.border_width_bottom = 2 if selected else 1
	style.border_color = Color(0.84, 0.2, 0.14, 1.0) if selected else Color(0.64, 0.44, 0.24, 0.85)
	style.corner_radius_top_left = 3
	style.corner_radius_top_right = 3
	style.corner_radius_bottom_right = 3
	style.corner_radius_bottom_left = 3
	row.add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(hbox)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(18, 18)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if entry.get("icon_tex", null) != null:
		icon.texture = entry["icon_tex"] as Texture2D
	elif _items_tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = _items_tex
		atlas.region = Rect2(int(entry["icon"]) * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
		icon.texture = atlas
	hbox.add_child(icon)

	var name_lbl := Label.new()
	name_lbl.text = "%s (Tas: %d)" % [entry["name"], entry["owned"]]
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.add_theme_color_override("font_color", Color(0.24, 0.12, 0.04, 1))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(name_lbl)

	var price_lbl := Label.new()
	price_lbl.text = ("Beli %d G" % entry["price"]) if _mode == Mode.BUY else ("Jual +%d G" % entry["price"])
	price_lbl.add_theme_font_size_override("font_size", 10)
	price_lbl.add_theme_color_override("font_color", Color(0.58, 0.14, 0.08, 1) if _mode == Mode.BUY else Color(0.16, 0.46, 0.14, 1))
	price_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(price_lbl)

	row.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_selected_index = idx
			_execute_selected()
	)
	return row


func _on_money_changed(_amount: int) -> void:
	if panel.visible:
		_refresh()


func _on_tx_ok(msg: String) -> void:
	feedback_label.add_theme_color_override("font_color", Color(0.16, 0.44, 0.14, 1))
	feedback_label.text = msg
	if panel.visible:
		_refresh()


func _on_tx_fail(reason: String) -> void:
	feedback_label.add_theme_color_override("font_color", Color(0.72, 0.14, 0.1, 1))
	feedback_label.text = reason
