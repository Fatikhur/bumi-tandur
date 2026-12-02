extends Node
## Centralized currency and shop transaction manager for Bumi Tandur.
## Autoloaded as EconomyManager.

const ItemDataScript := preload("res://scripts/inventory/item_data.gd")

signal money_changed(new_amount: int)
signal transaction_completed(message: String)
signal transaction_failed(reason: String)

@export var starting_money: int = 100

var money: int = 100


func _ready() -> void:
	money = maxi(0, starting_money)


func can_afford(amount: int) -> bool:
	return amount >= 0 and money >= amount


func add_money(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	money_changed.emit(money)


func spend_money(amount: int) -> bool:
	if amount < 0 or money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	return true


func buy_item(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0:
		return false
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return false

	var item: ItemDataScript = inv.get_item_data(item_id)
	if item == null or item.buy_price <= 0:
		transaction_failed.emit("Barang tidak tersedia untuk dibeli.")
		return false

	var total_cost: int = item.buy_price * quantity
	if not can_afford(total_cost):
		transaction_failed.emit("Uang tidak cukup! Butuh %d G." % total_cost)
		return false

	# Check inventory space by attempting add_item; refund/abort if full.
	var leftover: int = inv.add_item(item_id, quantity)
	if leftover == quantity:
		transaction_failed.emit("Tas penuh! Tidak bisa membeli %s." % item.item_name)
		return false

	var bought: int = quantity - leftover
	var actual_cost: int = item.buy_price * bought
	spend_money(actual_cost)
	transaction_completed.emit("Membeli %s x%d (-%d G)" % [item.item_name, bought, actual_cost])
	return true


func sell_item(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0:
		return false
	var inv: Node = get_node_or_null("/root/InventoryManager")
	if inv == null:
		return false

	var item: ItemDataScript = inv.get_item_data(item_id)
	if item == null or item.sell_price <= 0:
		transaction_failed.emit("Barang ini tidak bisa dijual.")
		return false

	if not inv.has_item(item_id, quantity):
		transaction_failed.emit("Kamu tidak memiliki %s yang cukup." % item.item_name)
		return false

	if not inv.remove_item(item_id, quantity):
		return false

	var total_earn: int = item.sell_price * quantity
	add_money(total_earn)
	transaction_completed.emit("Menjual %s x%d (+%d G)" % [item.item_name, quantity, total_earn])
	return true
