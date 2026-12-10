extends CanvasLayer

const WeaponPreviewScript := preload("res://scripts/ui/hud/weapon_preview.gd")

@onready var hud_root = $Root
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

# seeds related code
const UI_SEED = preload("uid://bpc531oxiwrdi")
@onready var seed_list: VBoxContainer = $Root/SeedSlots
var _seed_slots: Dictionary[String, PanelContainer] = {}


const FALLBACK_SLOT_NAMES := ["Fists", "Sword", "Wand", "Shovel"]
const STORE_SCENE := preload("res://scenes/ui/screens/store/store_menu.tscn")

var _events = null
var _player: Node = null
var _selected_slot := -2
var _weapon_previews: Array = []
var _slot_weapons: Array = [null, null, null, null]
var _store = null

func _ready() -> void:
	interaction_prompt.hide()
	monster_counter.hide()
	_setup_weapon_previews()
	_events = get_node_or_null("/root/Events")
	if _events == null:
		return
	_events.health_changed.connect(_on_health_changed)
	_events.equip_new_weapon.connect(_on_equip_weapon)
	_events.bought_new_weapon.connect(_on_bought_weapon)
	_events.interaction_prompt_requested.connect(_on_interaction_prompt_requested)
	_events.interaction_prompt_hidden.connect(_on_interaction_prompt_hidden)
	_events.coins_changed.connect(_on_currency_changed)
	_events.time_changed.connect(_on_time_changed)
	_events.monsters_remaining_changed.connect(_on_monsters_remaining_changed)
	# store related events
	_events.open_shop.connect(_setup_store) 
	_events.close_shop.connect(_close_store)
	# seed related events
	_events.changed_current_seed.connect(_on_seed_changed)
	_events.change_selected_seed.connect(_on_seed_selected)

func _exit_tree() -> void:
	if _events == null:
		return
	_disconnect_event(_events.health_changed, _on_health_changed)
	_disconnect_event(_events.equip_new_weapon, _on_equip_weapon)
	_disconnect_event(_events.bought_new_weapon, _on_bought_weapon)
	_disconnect_event(_events.interaction_prompt_requested, _on_interaction_prompt_requested)
	_disconnect_event(_events.interaction_prompt_hidden, _on_interaction_prompt_hidden)
	_disconnect_event(_events.coins_changed, _on_currency_changed)
	_disconnect_event(_events.time_changed, _on_time_changed)
	_disconnect_event(_events.monsters_remaining_changed, _on_monsters_remaining_changed)
	_disconnect_event(_events.open_shop, _setup_store)
	_disconnect_event(_events.close_shop, _close_store)
	_disconnect_event(_events.changed_current_seed, _on_seed_changed)
	_disconnect_event(_events.change_selected_seed, _on_seed_selected)
	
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

# show which current weapon is selected
func _on_equip_weapon(index: int) -> void:
	for i in range(slot_panels.size()):
		slot_panels[i].theme_type_variation = &"SlotPanelSelected" if i == index else &"SlotPanel"

# update newly bought weapon
func _on_bought_weapon(new_weapon: BaseWeapon, slot: int) -> void:
	if slot < 0 or slot >= slot_labels.size():
		return
	slot_labels[slot].text = _weapon_display_name(new_weapon, slot)
	if slot < _weapon_previews.size():
		_weapon_previews[slot].set_weapon(new_weapon)


func _weapon_display_name(weapon: BaseWeapon, index: int) -> String:
	if weapon == null:
		return "Empty"
	var weapon_name = weapon.name
	weapon_name = "" if weapon_name == null else str(weapon_name)
	if weapon_name.is_empty() and not weapon.resource_path.is_empty():
		weapon_name = weapon.resource_path.get_file().get_basename()
	if weapon_name.is_empty():
		return FALLBACK_SLOT_NAMES[index] if index < FALLBACK_SLOT_NAMES.size() else "Item"
	return weapon_name

func _setup_store() -> void:
	if is_instance_valid(_store):
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		push_warning("HUD: no node in group 'player'")
		_events.close_shop.emit.call_deferred()
		return

	_store = STORE_SCENE.instantiate()
	add_child(_store)           # runs the store's _ready()
	_store.layer = layer + 1    # draw above the HUD

	if not _store.check_available():   # night: trader isn't there
		_events.close_shop.emit.call_deferred()
		get_tree().create_timer(2.5).timeout.connect(hide_interaction_prompt)
		return

	hud_root.hide()
	_store.open(player)

func _close_store() -> void:
	if not is_instance_valid(_store):
		return
	_store.close()          # not _on_close_pressed()
	_store.queue_free()
	_store = null
	hud_root.show()

## seed related 
# create, update or remove a seed slot
func _on_seed_changed(seed_name: String, icon: Texture2D, count: int) -> void:
	if count <= 0:
		if _seed_slots.has(seed_name):
			_seed_slots[seed_name].queue_free()
			_seed_slots.erase(seed_name)
		return

	if _seed_slots.has(seed_name):
		_seed_slots[seed_name].set_count(count)
		return

	var slot = UI_SEED.instantiate()
	seed_list.add_child(slot)
	slot.setup(seed_name, icon, count)
	_seed_slots[seed_name] = slot

# highlight the currently selected seed
func _on_seed_selected(seed_name: String) -> void:
	for slot_name in _seed_slots:
		_seed_slots[slot_name].set_selected(slot_name == seed_name)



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
