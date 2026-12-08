extends CanvasLayer
class_name Store

signal closed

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
		_upgrade_by_id[upgrade.id] = upgrade
		_add_card(upgrade.id)
	if not seeds.is_empty():
		_add_card(SEEDS)

func _input(event: InputEvent) -> void:
	if not root.visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("open_shop"):
		get_viewport().set_input_as_handled()
		close()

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
	_set_hud_visible(true)
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	closed.emit()

func _add_card(key: String) -> void:
	var card := ShopCard.new()
	item_grid.add_child(card)
	card.buy_pressed.connect(_on_buy_pressed.bind(key))
	_cards[key] = card

func _offer(key: String) -> Dictionary:
	var level: int = _player.get_upgrade_level(key)
	match key:
		MELEE:
			return _weapon_offer(melee_weapon, level)
		RANGED:
			return _weapon_offer(ranged_weapon, level)
		SEEDS:
			var seed_item := seeds[0]  # check these field names in PlantBase
			return {"name": seed_item.display_name, "description": seed_item.description,
				"icon": seed_item.icon, "cost": seed_item.price,
				"level": level, "max_level": 0, "maxed": false}
	var up: PlayerUpgrade = _upgrade_by_id[key]
	return {"name": up.display_name, "description": up.description, "icon": up.icon,
		"cost": up.base_cost + up.cost_step * level, "level": level,
		"max_level": up.max_level, "maxed": up.max_level > 0 and level >= up.max_level}

func _weapon_offer(tiers: Array[BaseWeapon], level: int) -> Dictionary:
	var next: BaseWeapon = tiers[mini(level, tiers.size() - 1)]
	return {"name": next.display_name, "description": next.description, "icon": next.icon,
		"cost": next.price, "level": level, "max_level": tiers.size(),
		"maxed": level >= tiers.size()}

func _refresh_all() -> void:
	coin_label.text = str(_player.current_coins)
	for key in _cards:
		_refresh_card(key)

func _refresh_card(key: String) -> void:
	var offer := _offer(key)
	var card = _cards[key]
	card.name_label.text = offer.name
	card.description.text = offer.description
	if offer.max_level > 0:
		card.level_label.text = "Lv. %d / %d" % [offer.level, offer.max_level]
	else:
		card.level_label.text = "Bought x%d" % offer.level
	card.button.text = "Maxed" if offer.maxed else "Buy"
	card.button.disabled = offer.maxed or _player.coins < offer.cost
	card.cost_label.text = "Owned" if offer.maxed else str(offer.cost)

func _on_buy_pressed(key: String) -> void:
	var offer := _offer(key)
	if offer.maxed or not _player.spend_coins(offer.cost):
		return
	var level: int = offer.level
	match key:
		MELEE: _player.upgrade_weapon(melee_weapon[level])
		RANGED: _player.upgrade_weapon(ranged_weapon[level])
		SEEDS: _player.add_seed(seeds[0])  # TODO: one card per seed
		_: _player.apply_upgrade(_upgrade_by_id[key], level + 1)
	_player.upgrade_levels[key] = level + 1
	Events.item_purchased.emit(key, level + 1, offer.cost)
	_refresh_all()
	_flash_card(key)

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
	close()
