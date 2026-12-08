#extends Node
# TODO: add all the store related things here and then fix

#func _setup_store() -> void:
#	_store = STORE_SCENE.instantiate()
#	add_child(_store)
#	if _store.has_signal("coins_changed"):
#		_store.coins_changed.connect(_on_store_coins_changed)
#	if _store.has_signal("seed_purchased"):
#		_store.seed_purchased.connect(_on_seed_purchased)
#	_on_store_coins_changed(int(_store.get_coins()))
	
#func _on_store_coins_changed(amount: int) -> void:
#	if hud != null:
#		hud.set_currency(amount)

#func _on_seed_purchased(_seed: PlantBase) -> void:
#	_message = "Cabbage seeds added"
#	_message_until = Time.get_ticks_msec() / 1000.0 + MESSAGE_SECONDS
