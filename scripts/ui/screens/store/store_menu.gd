extends CanvasLayer

signal coins_changed(amount: int)
signal coins_spent(amount: int)
signal upgrade_purchased(upgrade_id: String, level: int)
signal seed_purchased(seed: PlantBase)

const COIN_ICON := preload("res://assets/UI/icons/CoinIcon_v1.png")
const CABBAGE_SEED := preload("res://scripts/plants/plant1.tres")
const TRADER_UNAVAILABLE_MESSAGE := "The trader hasn't arrived yet. Come back during the day."
const TRADER_MESSAGE_SECONDS := 2.4
const MELEE_WEAPON_SLOT := 1
const RANGED_WEAPON_SLOT := 2
const HEALTH_BONUS_PER_LEVEL := 50
const HARVEST_BONUS_PER_LEVEL := 15
const BONUS_MAX_HEALTH_META := "bonus_max_health"
const HARVEST_BONUS_META := "harvest_bonus"
const MELEE_WEAPON_TIERS := [
	preload("res://scripts/weapon/sword2.tres"),
	preload("res://scripts/weapon/sword3.tres"),
	preload("res://scripts/weapon/sword4.tres"),
]
const RANGED_WEAPON_TIERS := [
	preload("res://scripts/weapon/wand2.tres"),
	preload("res://scripts/weapon/wand3.tres"),
	preload("res://scripts/weapon/wand4.tres"),
]

const UPGRADES := [
	{
		"id": "melee",
		"name": "Iron Sword",
		"description": "A sturdier blade for the close-range slot.",
		"base_cost": 50,
		"cost_step": 35,
		"max_level": 3,
	},
	{
		"id": "ranged",
		"name": "Oak Wand",
		"description": "A focused wand for the long-range slot.",
		"base_cost": 60,
		"cost_step": 40,
		"max_level": 3,
	},
	{
		"id": "health",
		"name": "Reinforced Heart",
		"description": "+50 max health per level.",
		"base_cost": 45,
		"cost_step": 30,
		"max_level": 3,
	},
	{
		"id": "harvest",
		"name": "Harvest Charm",
		"description": "+15 coins per harvest, per level.",
		"base_cost": 70,
		"cost_step": 45,
		"max_level": 3,
	},
	{
		"id": "seed_cabbage",
		"name": "Cabbage Seeds",
		"description": "Plant them in the soil. Harvest after three day/night cycles for coins.",
		"base_cost": 25,
		"cost_step": 0,
		"max_level": 0,
		"seed": true,
	},
]

@export var starting_coins := 120

@onready var root: Control = $Root
@onready var coin_label: Label = $Root/CenterContainer/Panel/VBox/Header/CoinBox/CoinRow/CoinLabel
@onready var item_grid: GridContainer = $Root/CenterContainer/Panel/VBox/Scroll/ItemGrid
@onready var status_label: Label = $Root/CenterContainer/Panel/VBox/StatusLabel
@onready var close_button: Button = $Root/CenterContainer/Panel/VBox/CloseButton

var _coins := 0
var _events = null
var _hud: CanvasLayer = null
var _message_label: Label = null
var _message_tween: Tween = null
var _upgrades := {}
var _levels := {}
var _buttons := {}
var _cost_labels := {}
var _level_labels := {}
var _cards := {}

func _ready() -> void:
	root.visible = false
	for upgrade in UPGRADES:
		var id: String = upgrade["id"]
		_upgrades[id] = upgrade
		_levels[id] = 0
		_build_card(upgrade)
	set_coins(starting_coins)
	_connect_events()
	coins_changed.emit(_coins)

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		if root.visible and event.is_action_pressed("ui_cancel"):
			close()
			get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_B:
		if root.visible:
			close()
		elif not get_tree().paused:
			open()
		else:
			return
		get_viewport().set_input_as_handled()
	elif root.visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()

func open() -> void:
	if root.visible:
		return
	if not _is_daytime():
		_show_trader_message()
		return
	if _message_tween != null and _message_tween.is_valid():
		_message_tween.kill()
	_hide_trader_message()
	root.visible = true
	_set_hud_visible(false)
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh_all()
	close_button.grab_focus()

func _is_daytime() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return true
	var controller := scene.find_child("DayNightController", true, false)
	if controller == null:
		return true
	var value = controller.get("is_daytime")
	return true if value == null else bool(value)

func _show_trader_message() -> void:
	if _message_label == null or not is_instance_valid(_message_label):
		_message_label = Label.new()
		_message_label.name = "TraderMessage"
		_message_label.visible = false
		_message_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_message_label.anchor_left = 0.5
		_message_label.anchor_right = 0.5
		_message_label.offset_left = -360.0
		_message_label.offset_right = 360.0
		_message_label.offset_top = 96.0
		_message_label.offset_bottom = 144.0
		_message_label.theme = root.theme
		_message_label.add_theme_font_size_override("font_size", 24)
		_message_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72, 1.0))
		_message_label.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03, 1.0))
		_message_label.add_theme_constant_override("outline_size", 8)
		add_child(_message_label)
	_message_label.text = TRADER_UNAVAILABLE_MESSAGE
	_message_label.modulate = Color.WHITE
	_message_label.visible = true
	if _message_tween != null and _message_tween.is_valid():
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(TRADER_MESSAGE_SECONDS)
	_message_tween.tween_property(_message_label, "modulate:a", 0.0, 0.25)
	_message_tween.tween_callback(_hide_trader_message)

func _hide_trader_message() -> void:
	if _message_label != null and is_instance_valid(_message_label):
		_message_label.visible = false
		_message_label.modulate = Color.WHITE

func close() -> void:
	if not root.visible:
		return
	root.visible = false
	_set_hud_visible(true)
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _set_hud_visible(is_visible: bool) -> void:
	if _hud == null or not is_instance_valid(_hud):
		var scene := get_tree().current_scene
		if scene != null:
			_hud = scene.find_child("Hud", true, false) as CanvasLayer
	if _hud != null and is_instance_valid(_hud):
		_hud.visible = is_visible

func set_coins(amount: int) -> void:
	_coins = maxi(amount, 0)
	_update_coin_label()
	_refresh_all()

func get_coins() -> int:
	return _coins

func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	set_coins(_coins + amount)
	coins_changed.emit(_coins)

func get_level(upgrade_id: String) -> int:
	return int(_levels.get(upgrade_id, 0))

func _connect_events() -> void:
	_events = get_node_or_null("/root/Events")
	if _events == null or not _events.has_signal("currency_changed"):
		return
	if not _events.currency_changed.is_connected(set_coins):
		_events.currency_changed.connect(set_coins)

func _disconnect_events() -> void:
	if _events == null or not _events.has_signal("currency_changed"):
		return
	if _events.currency_changed.is_connected(set_coins):
		_events.currency_changed.disconnect(set_coins)

func _exit_tree() -> void:
	_disconnect_events()

func _build_card(upgrade: Dictionary) -> void:
	var id: String = upgrade["id"]
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(350, 190)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.theme_type_variation = &"CardPanel"

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	card.add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	content.add_child(header)

	var name_label := Label.new()
	name_label.text = str(upgrade["name"])
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_size_override("font_size", 22)
	header.add_child(name_label)

	var level_label := Label.new()
	level_label.add_theme_font_size_override("font_size", 14)
	level_label.add_theme_color_override("font_color", Color(0.55, 0.8, 1.0, 1.0))
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(level_label)

	var description := Label.new()
	description.text = str(upgrade["description"])
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 14)
	description.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.65))
	description.custom_minimum_size = Vector2(0, 42)
	content.add_child(description)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(spacer)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	footer.alignment = BoxContainer.ALIGNMENT_END
	content.add_child(footer)

	var cost_icon := TextureRect.new()
	cost_icon.texture = COIN_ICON
	cost_icon.custom_minimum_size = Vector2(22, 22)
	cost_icon.expand_mode = 1
	cost_icon.stretch_mode = 5
	footer.add_child(cost_icon)

	var cost_label := Label.new()
	cost_label.add_theme_font_size_override("font_size", 18)
	cost_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55, 1.0))
	cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(cost_label)

	var buy_button := Button.new()
	buy_button.custom_minimum_size = Vector2(112, 44)
	buy_button.add_theme_font_size_override("font_size", 18)
	buy_button.pressed.connect(_on_buy_pressed.bind(id))
	footer.add_child(buy_button)

	item_grid.add_child(card)
	_cards[id] = card
	_buttons[id] = buy_button
	_cost_labels[id] = cost_label
	_level_labels[id] = level_label

func _refresh_all() -> void:
	for id in _upgrades:
		_refresh_card(id)

func _refresh_card(id: String) -> void:
	var upgrade: Dictionary = _upgrades[id]
	var level: int = _levels[id]
	var is_seed := bool(upgrade.get("seed", false))
	var max_level: int = upgrade["max_level"]
	var cost := _cost_for(id)
	var button: Button = _buttons[id]
	var cost_label: Label = _cost_labels[id]

	if is_seed:
		_level_labels[id].text = "Bought x%d" % level
	else:
		_level_labels[id].text = "Lv. %d / %d" % [level, max_level]

	if not is_seed and level >= max_level:
		button.text = "Maxed"
		button.disabled = true
		cost_label.text = "Owned"
		cost_label.add_theme_color_override("font_color", Color(0.6, 0.8, 0.65, 1.0))
		return

	button.text = "Buy"
	var can_afford := _coins >= cost
	button.disabled = not can_afford
	cost_label.text = str(cost)
	cost_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55, 1.0) if can_afford else Color(1.0, 0.45, 0.45, 1.0))

func _cost_for(id: String) -> int:
	var upgrade: Dictionary = _upgrades[id]
	var level: int = _levels[id]
	return int(upgrade["base_cost"]) + int(upgrade["cost_step"]) * level

func _on_buy_pressed(id: String) -> void:
	var upgrade: Dictionary = _upgrades.get(id, {})
	if upgrade.is_empty():
		return
	var level: int = _levels[id]
	var is_seed := bool(upgrade.get("seed", false))
	if not is_seed and level >= int(upgrade["max_level"]):
		return
	var cost := _cost_for(id)
	if _coins < cost:
		return
	_coins -= cost
	_levels[id] = level + 1
	if is_seed:
		_grant_seed()
		status_label.text = "Bought %s." % upgrade["name"]
	else:
		status_label.text = "%s upgraded to Lv. %d." % [upgrade["name"], _levels[id]]
		_apply_weapon_upgrade(id, _levels[id])
		_apply_stat_upgrade(id, _levels[id])
	_update_coin_label()
	_refresh_all()
	_flash_card(id)
	coins_changed.emit(_coins)
	coins_spent.emit(cost)
	if is_seed:
		seed_purchased.emit(CABBAGE_SEED)
	else:
		upgrade_purchased.emit(id, _levels[id])

func _apply_stat_upgrade(id: String, level: int) -> void:
	match id:
		"health":
			_apply_health_upgrade(level)
		"harvest":
			_apply_harvest_upgrade(level)

func _apply_health_upgrade(level: int) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var previous := int(player.get_meta(BONUS_MAX_HEALTH_META, 0))
	var target := level * HEALTH_BONUS_PER_LEVEL
	var delta := target - previous
	if delta == 0:
		return
	player.set_meta(BONUS_MAX_HEALTH_META, target)
	# MERGE-NOTE(wavesystem): jorge - adds to player.current_health (bkranz2-uni's health fix) and syncs the states
	var current = player.get("current_health")
	if current == null:
		return
	player.set("current_health", int(current + delta))
	for state in player.get("states"):
		if state != null:
			state.set("current_health", int(current + delta))

func _apply_harvest_upgrade(level: int) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	player.set_meta(HARVEST_BONUS_META, level * HARVEST_BONUS_PER_LEVEL)

func _apply_weapon_upgrade(id: String, level: int) -> void:
	var tiers: Array
	var slot := -1
	match id:
		"melee":
			tiers = MELEE_WEAPON_TIERS
			slot = MELEE_WEAPON_SLOT
		"ranged":
			tiers = RANGED_WEAPON_TIERS
			slot = RANGED_WEAPON_SLOT
		_:
			return
	if tiers.is_empty():
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var weapons = player.get("weapons")
	if not (weapons is Array) or slot >= weapons.size():
		return
	var new_weapon: BaseWeapon = tiers[clampi(level - 1, 0, tiers.size() - 1)]
	var previous = weapons[slot]
	if previous == new_weapon:
		return
	weapons[slot] = new_weapon
	if player.get("current_weapon") == previous:
		player.call("equip", slot)

func _grant_seed() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var seeds = player.get("seeds")
	if not (seeds is Array):
		return
	seeds.append(CABBAGE_SEED)
	var states = player.get("states")
	if states is Array:
		for state in states:
			if state != null:
				state.set("seeds", seeds)

func _update_coin_label() -> void:
	coin_label.text = str(_coins)

func _flash_card(id: String) -> void:
	var card: PanelContainer = _cards[id]
	if card == null:
		return
	card.modulate = Color(0.72, 1.0, 0.72, 1.0)
	var tween := create_tween()
	tween.tween_property(card, "modulate", Color.WHITE, 0.35)

func _on_close_pressed() -> void:
	close()
