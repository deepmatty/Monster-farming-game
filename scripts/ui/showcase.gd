extends Node

func _ready() -> void:
	var old_ui := get_node_or_null("BaseLevel/UI")
	if old_ui:
		old_ui.queue_free()

	var hud := get_node_or_null("Hud")
	if hud == null:
		return
	var health_bar := hud.get_node_or_null("Root/HealthBar")
	if health_bar:
		health_bar.set_health(18.0, 24.0, false)
	var currency := hud.get_node_or_null("Root/CurrencyCounter")
	if currency:
		currency.set_value(42)
	var monsters := hud.get_node_or_null("Root/MonsterCounter")
	if monsters:
		monsters.set_value(3)
		monsters.show()
