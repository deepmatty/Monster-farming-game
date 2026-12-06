extends CanvasLayer

const WeaponPreviewScript := preload("res://scripts/ui/hud/weapon_preview.gd")

@onready var health_bar = $Root/HealthBar
@onready var day_night_sign = $Root/DayNightSign
@onready var currency_counter = $Root/CurrencyCounter
@onready var monster_counter = $Root/MonsterCounter
@onready var interaction_prompt: PanelContainer = $Root/InteractionPrompt
@onready var interaction_label: Label = $Root/InteractionPrompt/InteractionLabel
@onready var slot_panels: Array[PanelContainer] = [
	$Root/WeaponSlots/Slot1,
	$Root/WeaponSlots/Slot2,
	$Root/WeaponSlots/Slot3,
	$Root/WeaponSlots/Slot4,
]
@onready var slot_labels: Array[Label] = [
	$Root/WeaponSlots/Slot1/VBox/Item,
	$Root/WeaponSlots/Slot2/VBox/Item,
	$Root/WeaponSlots/Slot3/VBox/Item,
	$Root/WeaponSlots/Slot4/VBox/Item,
]

const FALLBACK_SLOT_NAMES := ["Fists", "Sword", "Wand", "Shovel"]
const WEAPON_NAMES := {
	"fist": "Fists",
	"sword1": "Sword",
	"sword2": "Iron Sword",
	"sword3": "Steel Sword",
	"sword4": "Knight Sword",
	"wand1": "Wand",
	"wand2": "Oak Wand",
	"wand3": "Runed Staff",
	"wand4": "Arcane Staff",
	"farming1": "Shovel",
}

var _events = null
var _player: Node = null
var _selected_slot := -2
var _weapon_previews: Array = []
var _slot_weapons: Array = [null, null, null, null]

func _ready() -> void:
	interaction_prompt.hide()
	monster_counter.hide()
	_setup_weapon_previews()
	_sync_weapon_slots()
	_events = get_node_or_null("/root/Events")
	if _events == null:
		return
	_events.health_changed.connect(_on_health_changed)
	_events.currency_changed.connect(_on_currency_changed)
	_events.time_changed.connect(_on_time_changed)
	_events.monsters_remaining_changed.connect(_on_monsters_remaining_changed)
	_events.interaction_prompt_requested.connect(_on_interaction_prompt_requested)
	_events.interaction_prompt_hidden.connect(_on_interaction_prompt_hidden)

func _process(_delta: float) -> void:
	_sync_weapon_slots()

func _exit_tree() -> void:
	if _events == null:
		return
	_disconnect_event(_events.health_changed, _on_health_changed)
	_disconnect_event(_events.currency_changed, _on_currency_changed)
	_disconnect_event(_events.time_changed, _on_time_changed)
	_disconnect_event(_events.monsters_remaining_changed, _on_monsters_remaining_changed)
	_disconnect_event(_events.interaction_prompt_requested, _on_interaction_prompt_requested)
	_disconnect_event(_events.interaction_prompt_hidden, _on_interaction_prompt_hidden)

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

func _setup_weapon_previews() -> void:
	if not _weapon_previews.is_empty():
		return
	for slot in slot_panels:
		var vbox := slot.get_node_or_null("VBox")
		if vbox == null:
			continue
		var preview = WeaponPreviewScript.new()
		vbox.add_child(preview)
		vbox.move_child(preview, 1)
		_weapon_previews.append(preview)

func _sync_weapon_slots() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		return
	var weapons = _player.get("weapons")
	if not (weapons is Array):
		return
	var current = _player.get("current_weapon")
	var selected := -1
	for i in range(slot_labels.size()):
		var weapon: Resource = null
		if i < weapons.size():
			weapon = weapons[i] as Resource
		var display := _weapon_display_name(weapon, i)
		if slot_labels[i].text != display:
			slot_labels[i].text = display
		if i < _weapon_previews.size() and i < _slot_weapons.size() and _slot_weapons[i] != weapon:
			_slot_weapons[i] = weapon
			_weapon_previews[i].set_weapon(weapon)
		if weapon != null and weapon == current:
			selected = i
	if selected == _selected_slot:
		return
	_selected_slot = selected
	for i in range(slot_panels.size()):
		var variation: StringName = &"SlotPanelSelected" if i == selected else &"SlotPanel"
		slot_panels[i].theme_type_variation = variation

func _weapon_display_name(weapon: Resource, index: int) -> String:
	if weapon == null:
		return "Empty"
	var raw_value = weapon.get("name")
	var raw := "" if raw_value == null else str(raw_value)
	if raw.is_empty() and not weapon.resource_path.is_empty():
		raw = weapon.resource_path.get_file().get_basename()
	if raw.is_empty():
		return FALLBACK_SLOT_NAMES[index] if index < FALLBACK_SLOT_NAMES.size() else "Item"
	if WEAPON_NAMES.has(raw):
		return str(WEAPON_NAMES[raw])
	return raw.capitalize()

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
