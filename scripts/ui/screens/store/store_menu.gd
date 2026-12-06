extends CanvasLayer

signal coins_changed(amount: int)
signal coins_spent(amount: int)
signal upgrade_purchased(upgrade_id: String, level: int)

const COIN_ICON := preload("res://assets/UI/icons/CoinIcon_v1.png")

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
		"description": "Raises the player's maximum health.",
		"base_cost": 45,
		"cost_step": 30,
		"max_level": 3,
	},
	{
		"id": "harvest",
		"name": "Harvest Charm",
		"description": "Improves the value of future crops.",
		"base_cost": 70,
		"cost_step": 45,
		"max_level": 3,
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
	root.visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh_all()
	close_button.grab_focus()

func close() -> void:
	if not root.visible:
		return
	root.visible = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func set_coins(amount: int) -> void:
	_coins = maxi(amount, 0)
	_update_coin_label()
	_refresh_all()

func get_coins() -> int:
	return _coins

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
	card.add_theme_stylebox_override("panel", _make_card_style())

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
	_apply_button_styles(buy_button)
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
	var max_level: int = upgrade["max_level"]
	var maxed := level >= max_level
	var cost := _cost_for(id)
	var button: Button = _buttons[id]
	var cost_label: Label = _cost_labels[id]
	_level_labels[id].text = "Lv. %d / %d" % [level, max_level]

	if maxed:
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
	if level >= int(upgrade["max_level"]):
		return
	var cost := _cost_for(id)
	if _coins < cost:
		return
	_coins -= cost
	_levels[id] = level + 1
	status_label.text = "%s upgraded to Lv. %d." % [upgrade["name"], _levels[id]]
	_update_coin_label()
	_refresh_all()
	_flash_card(id)
	coins_changed.emit(_coins)
	coins_spent.emit(cost)
	upgrade_purchased.emit(id, _levels[id])

func _update_coin_label() -> void:
	coin_label.text = str(_coins)

func _flash_card(id: String) -> void:
	var card: PanelContainer = _cards[id]
	if card == null:
		return
	card.modulate = Color(0.72, 1.0, 0.72, 1.0)
	var tween := create_tween()
	tween.tween_property(card, "modulate", Color.WHITE, 0.35)

func _make_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.11, 0.15, 1.0)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.25, 0.5, 0.8, 0.35)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_right = 12
	style.corner_radius_bottom_left = 12
	style.content_margin_left = 20.0
	style.content_margin_top = 18.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 18.0
	return style

func _apply_button_styles(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _make_button_style(Color(0.12, 0.14, 0.18, 1.0)))
	button.add_theme_stylebox_override("hover", _make_button_style(Color(0.16, 0.3, 0.48, 1.0)))
	button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.1, 0.2, 0.34, 1.0)))
	button.add_theme_stylebox_override("focus", _make_focus_style())
	button.add_theme_stylebox_override("disabled", _make_button_style(Color(0.09, 0.1, 0.13, 1.0)))

func _make_button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_right = 8
	style.corner_radius_bottom_left = 8
	style.content_margin_left = 16.0
	style.content_margin_top = 10.0
	style.content_margin_right = 16.0
	style.content_margin_bottom = 10.0
	return style

func _make_focus_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.35, 0.65, 1.0, 1.0)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_right = 8
	style.corner_radius_bottom_left = 8
	return style

func _on_close_pressed() -> void:
	close()
