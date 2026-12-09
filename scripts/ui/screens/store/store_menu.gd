extends CanvasLayer
class_name Store

const BUTTON_BROWN = preload("uid://j5npfy8s7jju")
const TRADER_UNAVAILABLE_MESSAGE := "The trader hasn't arrived yet. Come back during the day."
const MELEE := "melee"
const RANGED := "ranged"
const SEED_PREFIX := "seed:"

@export var melee_weapon: Array[BaseWeapon] = []
@export var ranged_weapon: Array[BaseWeapon] = []
@export var player_upgrade: Array[PlayerUpgrade] = []
@export var seeds: Array[PlantBase] = []

@onready var root: Control = $Root
@onready var coin_label: Label = $Root/CenterContainer/Panel/VBox/Header/CoinBox/CoinRow/CoinLabel
@onready var item_grid: GridContainer = $Root/CenterContainer/Panel/VBox/Scroll/ItemGrid
@onready var close_button: Button = $Root/CenterContainer/Panel/VBox/CloseButton

var _player: Node
var _upgrade_by_id := {}
var _cards := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # must work while paused
	root.visible = false
	if not melee_weapon.is_empty():
		_add_card(MELEE)
	if not ranged_weapon.is_empty():
		_add_card(RANGED)
	for upgrade in player_upgrade:
		_upgrade_by_id[upgrade.type] = upgrade
		_add_card(upgrade.type)
	for i in seeds.size():
		_add_card(SEED_PREFIX + str(i))

func _input(event: InputEvent) -> void:
	if not root.visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("open_store"):
		print("pressed key in shop")
		get_viewport().set_input_as_handled()
		_on_close_pressed()

# called from the state machine to see if store is available
func check_available() -> bool:
	if _is_daytime():
		return true
	_show_trader_message(TRADER_UNAVAILABLE_MESSAGE, BUTTON_BROWN)
	return false

func open(player: Node) -> void:
	if root.visible:
		return
	_player = player
	_hide_trader_message()
	_refresh_all()
	root.visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	close_button.grab_focus()

func close() -> void:
	if not root.visible:
		return
	root.visible = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _add_card(key: String) -> void:
	var card := ShopCard.new()
	item_grid.add_child(card)
	card.buy_pressed.connect(_on_buy_pressed.bind(key))
	_cards[key] = card

func _offer(key: String) -> Dictionary:
	if key.begins_with(SEED_PREFIX):
		return _seeds_offer(key)
	match key:
		MELEE:
			return _weapon_offer(melee_weapon)
		RANGED:
			return _weapon_offer(ranged_weapon)
	var up: PlayerUpgrade = _upgrade_by_id[key]
	return {"name": up.name, "description": up.description, "icon": up.icon,
		"cost": up.cost}

func _weapon_offer(weapon_array: Array[BaseWeapon]) -> Dictionary:
	if weapon_array.is_empty():
		return {}
	var slot := 1 if weapon_array == melee_weapon else 2
	var index := weapon_array.find(_player.weapons[slot]) + 1  # the one after yours
	var maxed := index >= weapon_array.size()
	var next: BaseWeapon = weapon_array[-1] if maxed else weapon_array[index]
	return {"name": next.name, "description": next.description, "icon": next.icon,
		"cost": next.cost, "maxed": maxed, "item": next}

func _seed_for(key: String) -> PlantBase:
	return seeds[int(key.trim_prefix(SEED_PREFIX))]

func _seeds_offer(key: String) -> Dictionary:
	var seed_item := _seed_for(key)
	return {"name": seed_item.plant_name, "description": seed_item.description,
			"icon": seed_item.icon, "cost": seed_item.buy_price}

func _refresh_all() -> void:
	coin_label.text = str(_player.current_coins)
	for key in _cards:
		_refresh_card(key)

func _refresh_card(key: String) -> void:
	var offer := _offer(key)
	var card: ShopCard = _cards[key]
	var maxed: bool = offer.get("maxed", false)
	card.name_label.text = offer.name
	card.description.text = offer.description
	card.icon_rect.texture = offer.icon
	card.level_label.hide()
	card.button.text = "Maxed" if maxed else "Buy"
	card.button.disabled = maxed or _player.current_coins < offer.cost
	card.cost_label.text = "Owned" if maxed else str(offer.cost)

func _on_buy_pressed(key: String) -> void:
	var offer := _offer(key)
	if offer.get("maxed", false) or not _player.spend_coins(offer.cost):
		return
	if key.begins_with(SEED_PREFIX):
		_player.add_seed(_seed_for(key))
	else:
		match key:
			MELEE, RANGED: _player.upgrade_weapon(offer.item)
			_: _player.add_player_update(_upgrade_by_id[key])
	_refresh_all()
	_flash_card(key)

# just shows if its currently daytime
func _is_daytime() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return true
	var controller := scene.find_child("DayNightController", true, false)
	if controller == null:
		return true
	var value = controller.get("is_daytime")
	return true if value == null else bool(value)

func _show_trader_message(message: String, icon: Texture2D) -> void:
	Events.interaction_prompt_requested.emit(message, icon)

func _hide_trader_message() -> void:
	Events.interaction_prompt_hidden.emit()

func _flash_card(key: String) -> void:
	var card: Control = _cards[key]
	card.modulate = Color(0.72, 1.0, 0.72)
	create_tween().tween_property(card, "modulate", Color.WHITE, 0.35)

func _on_close_pressed() -> void:
	Events.close_shop.emit()
