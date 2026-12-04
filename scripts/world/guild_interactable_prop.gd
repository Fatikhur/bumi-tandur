class_name GuildInteractableProp
extends "res://scripts/core/interactable.gd"
## Modular interactable for fantasy Guild Hall props: lore plaques,
## dynamic Guild Rank / Trophy display, and the Arcane Mana Crystal shrine.

signal crystal_blessing_used(player: Node)

const MessageBoxScript := preload("res://scripts/ui/message_box.gd")

enum PropMode {
	LORE = 0,
	RANK_TROPHY = 1,
	MANA_CRYSTAL = 2,
}

@export var prop_mode: PropMode = PropMode.LORE
@export var title_text: String = "Balai Guild Petualang"
@export_multiline var message_text: String = "Sebuah peninggalan bersejarah milik Guild Petualang Bumi Tandur."


func can_interact(interactor: Node) -> bool:
	if not super.can_interact(interactor):
		return false
	var msg_box := _get_message_box()
	if msg_box != null and msg_box.is_open():
		return false
	return true


func _on_interact(interactor: Node) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_ui_click"):
		am.play_ui_click()

	match prop_mode:
		PropMode.RANK_TROPHY:
			_show_rank_trophy()
		PropMode.MANA_CRYSTAL:
			_activate_mana_crystal(interactor)
		_:
			_show_message(title_text, message_text)


func _show_rank_trophy() -> void:
	var qm: Node = get_node_or_null("/root/QuestManager")
	var completed_count: int = 0
	var total_count: int = 0
	if qm != null and qm.has_method("get_all_quests"):
		var quests: Array = qm.get_all_quests()
		total_count = quests.size()
		for q in quests:
			var status: int = qm.get_status(q.quest_id)
			if status >= 2:
				completed_count += 1

	var rank_name: String = _compute_guild_rank(completed_count)
	var body: String = "Peringkat Petualangmu: %s\nMisi Guild Selesai: %d / %d\n\nSelesaikan lebih banyak quest dari Papan Quest untuk mengukir namamu di Aula Kehormatan!" % [
		rank_name,
		completed_count,
		total_count,
	]
	_show_message(title_text, body)


func _activate_mana_crystal(interactor: Node) -> void:
	var player: Node = interactor.get_parent() if interactor != null else null
	if player != null and player.has_method("get_combat"):
		var combat: Node = player.get_combat()
		if combat != null and combat.has_method("heal_full"):
			combat.heal_full()
	crystal_blessing_used.emit(player)
	_show_message(
		title_text,
		"Cahaya biru hangat dari Kristal Mana mengalir ke tubuhmu! HP pulih sepenuhnya dan semangat bertualangmu kembali menyala."
	)


func _compute_guild_rank(completed: int) -> String:
	if completed >= 6:
		return "Rank S — Legenda Bumi Tandur"
	if completed >= 4:
		return "Rank A — Ksatria Mithril"
	if completed >= 3:
		return "Rank B — Petualang Emas"
	if completed >= 2:
		return "Rank C — Petualang Perak"
	if completed >= 1:
		return "Rank D — Petualang Perunggu"
	return "Rank F — Petualang Pemula"


func _show_message(title: String, body: String) -> void:
	var msg_box := _get_message_box()
	if msg_box != null:
		msg_box.show_message(title, body)


func _get_message_box() -> MessageBoxScript:
	var node: Node = get_tree().get_first_node_in_group("message_box")
	if node is MessageBoxScript:
		return node as MessageBoxScript
	return null
