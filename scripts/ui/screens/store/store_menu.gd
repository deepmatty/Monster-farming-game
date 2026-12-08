extends CanvasLayer
class_name Store

const BUTTON_BROWN = preload("uid://j5npfy8s7jju")
const TRADER_UNAVAILABLE_MESSAGE := "The trader hasn't arrived yet. Come back during the day."
const MELEE := "melee"
const RANGED := "ranged"
const SEEDS := "seeds"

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
var _hud: CanvasLayer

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
	if not seeds.is_empty():
		_add_card(SEEDS)

func _input(event: InputEvent) -> void:
	if not root.visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("open_store"):
		get_viewport().set_input_as_handled()
		_on_close_pressed()

# The state machine calls this BEFORE switching to the shop state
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
	_set_hud_visible(false)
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
	match key:
		MELEE:
			return _weapon_offer(melee_weapon)
		RANGED:
			return _weapon_offer(ranged_weapon)
		SEEDS:
			var seed_item := seeds[0]  
			return {"name": seed_item.plant_name, "description": seed_item.description,
				"icon": seed_item.icon, "cost": seed_item.buy_price}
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
	match key:
		MELEE, RANGED: _player.upgrade_weapon(offer.item)
		SEEDS: _player.add_seed(seeds[0])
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

func _set_hud_visible(value: bool) -> void:
	if not is_instance_valid(_hud):
		var scene := get_tree().current_scene
		if scene != null:
			_hud = scene.find_child("Hud", true, false) as CanvasLayer
	if is_instance_valid(_hud):
		_hud.visible = value

func _flash_card(key: String) -> void:
	var card: Control = _cards[key]
	card.modulate = Color(0.72, 1.0, 0.72)
	create_tween().tween_property(card, "modulate", Color.WHITE, 0.35)

func _on_close_pressed() -> void:
	Events.close_shop.emit()
