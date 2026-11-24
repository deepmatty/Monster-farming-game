extends Node

const MAX_HEALTH := 24.0
var health := 24.0
var money := 0
var _day := 1
var _hour := 8.0
var _events = null

func _ready() -> void:
	_events = get_node_or_null("/root/Events")
	if _events == null:
		return
	_events.health_changed.emit(health, MAX_HEALTH)
	_events.currency_changed.emit(money)
	_events.time_changed.emit(1, _hour)
	_events.monsters_remaining_changed.emit(0)
	_events.interaction_prompt_hidden.emit()

func _unhandled_input(event: InputEvent) -> void:
	if _events == null:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_1:
			health = maxf(health - 2.0, 0.0)
			_events.health_changed.emit(health, MAX_HEALTH)
		KEY_2:
			health = minf(health + 2.0, MAX_HEALTH)
			_events.health_changed.emit(health, MAX_HEALTH)
		KEY_3:
			money += 10
			_events.currency_changed.emit(money)
		KEY_4:
			_events.interaction_prompt_requested.emit("Water plant", null)
		KEY_5:
			_events.interaction_prompt_hidden.emit()
		KEY_6:
			if _hour >= 6.0 and _hour < 18.0:
				_hour = 20.0
			else:
				_hour = 8.0
				_day += 1
			_events.time_changed.emit(_day, _hour)
		KEY_7:
			_events.monsters_remaining_changed.emit(5)
