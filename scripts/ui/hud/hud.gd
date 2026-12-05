extends CanvasLayer

@onready var health_bar = $Root/HealthBar
@onready var day_night_sign = $Root/DayNightSign
@onready var currency_counter = $Root/CurrencyCounter
@onready var monster_counter = $Root/MonsterCounter
@onready var interaction_prompt: PanelContainer = $Root/InteractionPrompt
@onready var interaction_label: Label = $Root/InteractionPrompt/InteractionLabel
@onready var melee_label: Label = $Root/WeaponSlots/MeleeSlot/MeleeLabel
@onready var ranged_label: Label = $Root/WeaponSlots/RangedSlot/RangedLabel

var _events = null

func _ready() -> void:
	interaction_prompt.hide()
	monster_counter.hide()
	_events = get_node_or_null("/root/Events")
	if _events == null:
		return
	_events.health_changed.connect(_on_health_changed)
	_events.currency_changed.connect(_on_currency_changed)
	_events.time_changed.connect(_on_time_changed)
	_events.monsters_remaining_changed.connect(_on_monsters_remaining_changed)
	_events.interaction_prompt_requested.connect(_on_interaction_prompt_requested)
	_events.interaction_prompt_hidden.connect(_on_interaction_prompt_hidden)
	_events.weapon_slot_changed.connect(_on_weapon_slot_changed)

func _exit_tree() -> void:
	if _events == null:
		return
	_disconnect_event(_events.health_changed, _on_health_changed)
	_disconnect_event(_events.currency_changed, _on_currency_changed)
	_disconnect_event(_events.time_changed, _on_time_changed)
	_disconnect_event(_events.monsters_remaining_changed, _on_monsters_remaining_changed)
	_disconnect_event(_events.interaction_prompt_requested, _on_interaction_prompt_requested)
	_disconnect_event(_events.interaction_prompt_hidden, _on_interaction_prompt_hidden)
	_disconnect_event(_events.weapon_slot_changed, _on_weapon_slot_changed)

func _disconnect_event(event: Signal, callback: Callable) -> void:
	if event.is_connected(callback):
		event.disconnect(callback)

func set_health(current: float, maximum: float) -> void:
	health_bar.set_health(current, maximum)

func set_currency(amount: int) -> void:
	currency_counter.set_value(amount)

func set_time(day: int, hour: float) -> void:
	day_night_sign.set_day(day)
	day_night_sign.set_day_night(hour >= 6.0 and hour < 18.0)

func set_monsters_remaining(count: int) -> void:
	monster_counter.set_value(count)
	monster_counter.visible = count > 0

func show_interaction_prompt(text: String, _icon: Texture2D = null) -> void:
	interaction_label.text = text
	interaction_prompt.show()

func hide_interaction_prompt() -> void:
	interaction_prompt.hide()

func set_weapon_slot(slot: StringName, weapon: Resource) -> void:
	var label := melee_label if slot == &"melee" else ranged_label
	var display := "Empty"
	if weapon != null:
		var display_name = weapon.get("display_name")
		if display_name != null:
			display = str(display_name)
	label.text = display

func _on_health_changed(current: float, maximum: float) -> void:
	set_health(current, maximum)

func _on_currency_changed(amount: int) -> void:
	set_currency(amount)

func _on_time_changed(day: int, hour: float) -> void:
	set_time(day, hour)

func _on_monsters_remaining_changed(count: int) -> void:
	set_monsters_remaining(count)

func _on_interaction_prompt_requested(text: String, icon: Texture2D) -> void:
	show_interaction_prompt(text, icon)

func _on_interaction_prompt_hidden() -> void:
	hide_interaction_prompt()

func _on_weapon_slot_changed(slot: StringName, weapon: Resource) -> void:
	set_weapon_slot(slot, weapon)
