extends Node

signal wallet_changed(new_balance: int)
signal inventory_changed()
signal transaction_logged(entry: Dictionary)

var wallet: int = 5000
var bank_balance: int = 25000
var inventory: Dictionary = {"medkit": 2, "energy_drink": 3, "repair_kit": 1}
var owned_vehicles: Array[String] = ["infinity_gt"]
var owned_properties: Array[String] = ["safehouse_crown"]
var transaction_history: Array[Dictionary] = []
var _processed_nonces: Dictionary = {}
var shops_data: Dictionary = {}

func _ready() -> void:
	_load_shops_data()

func _load_shops_data() -> void:
	var path := "res://data/items_and_shops.json"
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY:
			shops_data = parsed

func add_cash(amount: int, reason: String = "Reward") -> void:
	if amount <= 0:
		return
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		_rpc_request_reward.rpc_id(1, amount, reason)
		return
	wallet += amount
	_record_tx("CREDIT", amount, reason)
	wallet_changed.emit(wallet)

func try_purchase(item_id: String, price: int, category: String = "item", nonce: String = "") -> bool:
	if price < 0:
		return false
	if nonce != "" and _processed_nonces.has(nonce):
		return false
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		var tx_nonce := nonce if nonce != "" else str(Time.get_ticks_usec())
		_rpc_request_purchase.rpc_id(1, item_id, price, category, tx_nonce)
		return true

	if wallet < price:
		return false
	if nonce != "":
		_processed_nonces[nonce] = true
	wallet -= price
	match category:
		"vehicle":
			if not owned_vehicles.has(item_id):
				owned_vehicles.append(item_id)
		"property":
			if not owned_properties.has(item_id):
				owned_properties.append(item_id)
		"outfit":
			if SaveManager and not SaveManager.unlocked_outfits.has(item_id):
				SaveManager.unlocked_outfits.append(item_id)
		_:
			inventory[item_id] = int(inventory.get(item_id, 0)) + 1
	_record_tx("DEBIT", price, "%s:%s" % [category, item_id])
	wallet_changed.emit(wallet)
	inventory_changed.emit()
	if AudioManager:
		AudioManager.play_sfx("cash")
	return true

func use_item(item_id: String) -> bool:
	var count := int(inventory.get(item_id, 0))
	if count <= 0:
		return false
	inventory[item_id] = count - 1
	if inventory[item_id] <= 0:
		inventory.erase(item_id)
	inventory_changed.emit()
	return true

@rpc("any_peer", "call_local", "reliable")
func _rpc_request_purchase(item_id: String, price: int, category: String, nonce: String) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	var ok := try_purchase(item_id, price, category, nonce)
	_rpc_purchase_result.rpc_id(sender, ok, wallet, item_id, category)

@rpc("authority", "call_local", "reliable")
func _rpc_purchase_result(ok: bool, auth_wallet: int, item_id: String, category: String) -> void:
	wallet = auth_wallet
	if ok and category == "vehicle" and not owned_vehicles.has(item_id):
		owned_vehicles.append(item_id)
	wallet_changed.emit(wallet)
	inventory_changed.emit()

@rpc("any_peer", "call_local", "reliable")
func _rpc_request_reward(amount: int, reason: String) -> void:
	if not multiplayer.is_server():
		return
	var capped := clampi(amount, 0, 50000)
	add_cash(capped, reason)

func _record_tx(tx_type: String, amount: int, note: String) -> void:
	var entry := {
		"type": tx_type,
		"amount": amount,
		"note": note,
		"time": Time.get_unix_time_from_system()
	}
	transaction_history.push_front(entry)
	if transaction_history.size() > 50:
		transaction_history.resize(50)
	transaction_logged.emit(entry)

func serialize() -> Dictionary:
	return {
		"wallet": wallet,
		"bank_balance": bank_balance,
		"inventory": inventory,
		"owned_vehicles": owned_vehicles,
		"owned_properties": owned_properties
	}

func deserialize(data: Dictionary) -> void:
	wallet = int(data.get("wallet", 5000))
	bank_balance = int(data.get("bank_balance", 25000))
	inventory = data.get("inventory", {}).duplicate()
	owned_vehicles.clear()
	for v in data.get("owned_vehicles", ["infinity_gt"]):
		owned_vehicles.append(str(v))
	owned_properties.clear()
	for p in data.get("owned_properties", ["safehouse_crown"]):
		owned_properties.append(str(p))
	wallet_changed.emit(wallet)
	inventory_changed.emit()

func reset() -> void:
	wallet = 5000
	bank_balance = 25000
	inventory = {"medkit": 2, "energy_drink": 3, "repair_kit": 1}
	owned_vehicles = ["infinity_gt"]
	owned_properties = ["safehouse_crown"]
	transaction_history.clear()
	wallet_changed.emit(wallet)
	inventory_changed.emit()
