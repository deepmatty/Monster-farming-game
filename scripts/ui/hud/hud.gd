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
	_events.health_changed.disconnect(_on_health_changed)
	_events.currency_changed.disconnect(_on_currency_changed)
	_events.time_changed.disconnect(_on_time_changed)
	_events.monsters_remaining_changed.disconnect(_on_monsters_remaining_changed)
	_events.interaction_prompt_requested.disconnect(_on_interaction_prompt_requested)
	_events.interaction_prompt_hidden.disconnect(_on_interaction_prompt_hidden)
	_events.weapon_slot_changed.disconnect(_on_weapon_slot_changed)

func _on_health_changed(current: float, maximum: float) -> void:
	health_bar.set_health(current, maximum)

func _on_currency_changed(amount: int) -> void:
	currency_counter.set_value(amount)

func _on_time_changed(day: int, hour: float) -> void:
	day_night_sign.set_day(day)
	day_night_sign.set_day_night(hour >= 6.0 and hour < 18.0)

func _on_monsters_remaining_changed(count: int) -> void:
	monster_counter.set_value(count)
	monster_counter.visible = count > 0

func _on_interaction_prompt_requested(text: String, _icon: Texture2D) -> void:
	interaction_label.text = text
	interaction_prompt.show()

func _on_interaction_prompt_hidden() -> void:
	interaction_prompt.hide()

func _on_weapon_slot_changed(slot: StringName, weapon: Resource) -> void:
	var label := melee_label if slot == &"melee" else ranged_label
	var display := "Empty"
	if weapon != null:
		var display_name = weapon.get("display_name")
		if display_name != null:
			display = str(display_name)
	label.text = display
