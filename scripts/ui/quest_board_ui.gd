class_name QuestBoardUI
extends CanvasLayer
## Adventurer Guild Quest Board & Quest Tracker UI connected to QuestManager.

const QuestDataScript := preload("res://scripts/quest/quest_data.gd")

signal opened
signal closed

@onready var panel: PanelContainer = $Center/Panel
@onready var title_label: Label = $Center/Panel/Margin/VBox/Header/TitleLabel
@onready var list_vbox: VBoxContainer = $Center/Panel/Margin/VBox/ListBox/ListMargin/ListVBox
@onready var detail_label: Label = $Center/Panel/Margin/VBox/DetailLabel
@onready var action_btn: Button = $Center/Panel/Margin/VBox/Footer/ActionBtn
@onready var feedback_label: Label = $Center/Panel/Margin/VBox/FeedbackLabel

var _selected_index: int = 0
var _quest_ids: Array[String] = []
var _board_mode: bool = true # true = Guild Board (can accept & claim), false = Tracker view [Q]


func _ready() -> void:
	add_to_group("quest_board_ui")
	layer = 9
	panel.visible = false
	_style_action_button()
	action_btn.pressed.connect(_on_action_pressed)

	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm != null and qm.has_signal("quest_updated"):
		qm.quest_updated.connect(func(_qid: String) -> void:
			if panel.visible:
				_refresh()
		)


func is_open() -> bool:
	return panel.visible


func open(board_mode: bool = true) -> void:
	_board_mode = board_mode
	_selected_index = 0
	title_label.text = "Papan Quest Guild" if _board_mode else "Catatan Quest Aktif"
	feedback_label.text = "Pilih quest lalu tekan [E/Enter] atau klik tombol aksi."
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

	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("toggle_quest"):
		close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		if not _quest_ids.is_empty():
			_selected_index = (_selected_index - 1 + _quest_ids.size()) % _quest_ids.size()
			_refresh()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		if not _quest_ids.is_empty():
			_selected_index = (_selected_index + 1) % _quest_ids.size()
			_refresh()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_on_action_pressed()
		get_viewport().set_input_as_handled()


func _refresh() -> void:
	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm == null:
		return

	for child in list_vbox.get_children():
		child.queue_free()
	_quest_ids.clear()

	var all_quests: Array = qm.get_all_quests()
	for q in all_quests:
		if not (q is QuestDataScript):
			continue
		var qd := q as QuestDataScript
		var st: int = qm.get_status(qd.quest_id)
		if not _board_mode and st == 0:
			continue
		_quest_ids.append(qd.quest_id)

	if _quest_ids.is_empty():
		_selected_index = 0
		detail_label.text = "Belum ada quest aktif. Kunjungi Papan Quest di Balai Guild!"
		action_btn.disabled = true
		action_btn.text = "-"
		return

	_selected_index = clampi(_selected_index, 0, _quest_ids.size() - 1)

	for i in range(_quest_ids.size()):
		var qid: String = _quest_ids[i]
		var qd: QuestDataScript = qm.get_quest_data(qid)
		var st: int = qm.get_status(qid)
		var prog: int = qm.get_progress(qid)
		var status_tag: String = _status_label(st)

		var row := Button.new()
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_theme_font_size_override("font_size", 10)
		row.text = "%s [%s] (%d/%d)" % [qd.title, status_tag, prog, qd.target_count]
		var idx: int = i
		row.pressed.connect(func() -> void:
			_selected_index = idx
			_refresh()
		)
		_style_row_button(row, i == _selected_index)
		list_vbox.add_child(row)

	var sel_id: String = _quest_ids[_selected_index]
	var sel_q: QuestDataScript = qm.get_quest_data(sel_id)
	var sel_st: int = qm.get_status(sel_id)
	var reward_str: String = "%d G" % sel_q.reward_gold
	if not sel_q.reward_item_id.is_empty() and sel_q.reward_item_count > 0:
		reward_str += " + %s x%d" % [sel_q.reward_item_id, sel_q.reward_item_count]
	detail_label.text = "%s\nHadiah: %s" % [sel_q.description, reward_str]

	if sel_st == 0 and _board_mode:
		action_btn.disabled = false
		action_btn.text = "Terima Quest"
	elif sel_st == 2:
		action_btn.disabled = false
		action_btn.text = "Klaim Hadiah"
	elif sel_st == 1:
		action_btn.disabled = true
		action_btn.text = "Sedang Berjalan"
	else:
		action_btn.disabled = true
		action_btn.text = "Selesai & Diklaim"


func _on_action_pressed() -> void:
	if _quest_ids.is_empty():
		return
	var qm: Node = get_node_or_null("/root/QuestManager")
	if qm == null:
		return
	var qid: String = _quest_ids[_selected_index]
	var st: int = qm.get_status(qid)
	if st == 0 and _board_mode:
		if qm.accept_quest(qid):
			feedback_label.text = "Quest diterima! Pantau progres kapan saja dengan [Q]."
			_refresh()
	elif st == 2:
		if qm.claim_reward(qid):
			feedback_label.text = "Hadiah quest berhasil diklaim!"
			_refresh()
		else:
			feedback_label.text = "Barang quest di tas belum cukup untuk diserahkan!"
			_refresh()


func _style_row_button(btn: Button, is_selected: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.95, 0.80, 1.0) if is_selected else Color(0.95, 0.86, 0.66, 0.96)
	sb.border_width_left = 2 if is_selected else 1
	sb.border_width_top = 2 if is_selected else 1
	sb.border_width_right = 2 if is_selected else 1
	sb.border_width_bottom = 2 if is_selected else 1
	sb.border_color = Color(0.82, 0.28, 0.12, 1.0) if is_selected else Color(0.66, 0.44, 0.22, 0.85)
	sb.corner_radius_top_left = 3
	sb.corner_radius_top_right = 3
	sb.corner_radius_bottom_right = 3
	sb.corner_radius_bottom_left = 3
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3

	var sb_hover := sb.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(1.0, 0.97, 0.86, 1.0)

	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb_hover)
	btn.add_theme_stylebox_override("focus", sb_hover)

	var text_col: Color = Color(0.62, 0.14, 0.06, 1.0) if is_selected else Color(0.24, 0.13, 0.05, 1.0)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_focus_color", text_col)


func _style_action_button() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.76, 0.48, 0.20, 1.0)
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = Color(0.46, 0.26, 0.10, 1.0)
	sb.corner_radius_top_left = 3
	sb.corner_radius_top_right = 3
	sb.corner_radius_bottom_right = 3
	sb.corner_radius_bottom_left = 3
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3

	var sb_hover := sb.duplicate() as StyleBoxFlat
	sb_hover.bg_color = Color(0.84, 0.56, 0.24, 1.0)

	var sb_disabled := sb.duplicate() as StyleBoxFlat
	sb_disabled.bg_color = Color(0.78, 0.68, 0.50, 0.85)
	sb_disabled.border_color = Color(0.58, 0.44, 0.28, 0.75)

	action_btn.add_theme_stylebox_override("normal", sb)
	action_btn.add_theme_stylebox_override("hover", sb_hover)
	action_btn.add_theme_stylebox_override("pressed", sb_hover)
	action_btn.add_theme_stylebox_override("disabled", sb_disabled)
	action_btn.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90, 1.0))
	action_btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	action_btn.add_theme_color_override("font_disabled_color", Color(0.38, 0.26, 0.14, 0.9))


func _status_label(st: int) -> String:
	match st:
		0:
			return "Tersedia"
		1:
			return "Aktif"
		2:
			return "Siap Klaim"
		3:
			return "Selesai"
	return "-"
