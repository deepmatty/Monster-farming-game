extends Control

const STORE_SCENE := preload("res://scenes/ui/screens/store/store_menu.tscn")
const HARVEST_REWARD := 35
const HARVEST_BONUS_META := "harvest_bonus"
const BONUS_MAX_HEALTH_META := "bonus_max_health"
const INTERACT_DISTANCE := 2.2
const MESSAGE_SECONDS := 1.4

@onready var hud = $Hud
@onready var _legacy_prompt: Label = $InteractionLabel

var _player: Node = null
var _store = null
var _day_night: Node = null
var _interact_ray: RayCast3D = null
var _focus_target: Node = null
var _current_day := 1
var _last_is_day := true
var _day_night_ready := false
var _last_health := -1.0
var _last_max_health := -1.0
var _message := ""
var _message_until := 0.0

func _ready() -> void:
	_legacy_prompt.visible = false
	_legacy_prompt.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_setup_store()
	_ensure_player()
	_find_day_night()
	_sync_day_night()
	_sync_health(true)

func _process(_delta: float) -> void:
	_ensure_player()
	if _player == null:
		return
	_legacy_prompt.visible = false
	_sync_health()
	var day_night_changed := _sync_day_night()
	_focus_target = _find_focus_target()

	var now := Time.get_ticks_msec() / 1000.0
	if now < _message_until:
		hud.show_interaction_prompt(_message)
	else:
		_show_focus_prompt(_focus_target)

	if Input.is_action_just_pressed("interact_with_e") and _focus_target != null:
		if _focus_target is Plant:
			_interact_with_plant(_focus_target)
		elif _focus_target.has_method("interact") and not day_night_changed:
			_focus_target.call("interact")

func _setup_store() -> void:
	_store = STORE_SCENE.instantiate()
	add_child(_store)
	if _store.has_signal("coins_changed"):
		_store.coins_changed.connect(_on_store_coins_changed)
	if _store.has_signal("seed_purchased"):
		_store.seed_purchased.connect(_on_seed_purchased)
	_on_store_coins_changed(int(_store.get_coins()))

func _ensure_player() -> void:
	if _player != null and is_instance_valid(_player):
		return
	_player = get_tree().get_first_node_in_group("player")
	if _player != null:
		_setup_interact_ray()

func _setup_interact_ray() -> void:
	if _player == null or is_instance_valid(_interact_ray):
		return
	var camera := _player.get_node_or_null("Head/PlayerCamera")
	if camera == null:
		return
	_interact_ray = camera.get_node_or_null("UIInteractCast")
	if _interact_ray == null:
		_interact_ray = RayCast3D.new()
		_interact_ray.name = "UIInteractCast"
		_interact_ray.target_position = Vector3(0.0, -0.044, -INTERACT_DISTANCE)
		_interact_ray.collide_with_areas = true
		_interact_ray.collide_with_bodies = true
		_interact_ray.collision_mask = 1
		camera.add_child(_interact_ray)
	_exclude_player_colliders()

func _exclude_player_colliders() -> void:
	if _player == null or _interact_ray == null:
		return
	if _player is CollisionObject3D:
		_interact_ray.add_exception(_player)
	for node in _player.find_children("*", "CollisionObject3D", true, false):
		_interact_ray.add_exception(node)

func _find_day_night() -> void:
	var root := get_tree().current_scene
	if root == null:
		root = get_parent()
	if root == null:
		return
	_day_night = root.find_child("DayNightController", true, false)

func _sync_day_night() -> bool:
	if _day_night == null or not is_instance_valid(_day_night):
		_find_day_night()
		if _day_night == null:
			return false
	var is_day := bool(_day_night.get("is_daytime"))
	if not _day_night_ready:
		_day_night_ready = true
		_last_is_day = is_day
		_apply_time()
		return false
	if is_day == _last_is_day:
		return false
	if is_day:
		_current_day += 1
	_last_is_day = is_day
	_apply_time()
	return true

func _apply_time() -> void:
	var hour := 8.0 if _last_is_day else 20.0
	hud.set_time(_current_day, hour)

func _sync_health(force := false) -> void:
	if _player == null:
		return
	var maximum := _get_player_max_health(_player, 1.0)
	var current := _read_player_health(_player, maximum)
	if current < 0.0:
		return
	if not force and is_equal_approx(current, _last_health) and is_equal_approx(maximum, _last_max_health):
		return
	_last_health = current
	_last_max_health = maximum
	hud.set_health(current, maximum)

# MERGE-NOTE(wavesystem): jorge - reads player.current_health (bkranz2-uni's health fix); old per-state sum removed
func _read_player_health(player: Node, _maximum: float) -> float:
	var health = player.get("current_health")
	if health != null:
		return float(health)
	var active_state = player.get("active_state")
	if active_state == null:
		return -1.0
	var value = active_state.get("current_health")
	if value == null:
		return -1.0
	return float(value)

func _get_player_max_health(player: Node, fallback: float) -> float:
	var maximum := maxf(fallback, 1.0)
	var script = player.get_script()
	if script != null:
		var constants: Dictionary = script.get_script_constant_map()
		if constants.has("FULL_HEATH"):
			maximum = float(constants["FULL_HEATH"])
	return maxf(maximum + float(player.get_meta(BONUS_MAX_HEALTH_META, 0)), 1.0)

func _find_focus_target() -> Node:
	if _interact_ray == null or not is_instance_valid(_interact_ray):
		_setup_interact_ray()
	if _interact_ray == null:
		return null
	_interact_ray.force_raycast_update()
	if not _interact_ray.is_colliding():
		return null
	var collider := _interact_ray.get_collider()
	if collider == null:
		return null
	var parent: Node = collider.get_parent()
	if parent is Plant:
		return parent
	if parent != null and parent.has_method("interact"):
		return parent
	if collider.has_method("interact"):
		return collider
	return null

func _show_focus_prompt(target: Node) -> void:
	if target == null:
		hud.hide_interaction_prompt()
		return
	if target is Plant:
		var plant := target as Plant
		if not plant.is_planted:
			if not _has_shovel():
				hud.hide_interaction_prompt()
			elif _seed_count() > 0:
				hud.show_interaction_prompt("[E] Plant cabbage seeds")
			else:
				hud.show_interaction_prompt("No seeds - buy more with [B]")
		elif plant.finished_growing:
			if not _has_shovel():
				hud.hide_interaction_prompt()
			else:
				hud.show_interaction_prompt("[E] Harvest (+%d coins)" % _harvest_reward())
		else:
			var total_days := 0
			if plant.my_plant != null:
				total_days = plant.my_plant.days_to_grow
			hud.show_interaction_prompt("Growing... %d/%d days" % [plant.days_since_plant, total_days])
		return
	# MERGE-NOTE(wavesystem): jorge - added: objects can show their own prompt (light switch)
	if target.has_method("get_interaction_prompt"):
		hud.show_interaction_prompt(target.call("get_interaction_prompt"))
		return
	if target.has_method("interact"):
		hud.show_interaction_prompt("[E] Interact")
		return
	hud.hide_interaction_prompt()

func _interact_with_plant(plant: Plant) -> void:
	if not plant.is_planted:
		if not _has_shovel():
			return
		if _plant_seed(plant):
			_message = "Seeds planted"
			_message_until = Time.get_ticks_msec() / 1000.0 + MESSAGE_SECONDS
		else:
			_message = "No seeds - buy more with [B]"
			_message_until = Time.get_ticks_msec() / 1000.0 + MESSAGE_SECONDS
		return
	if not plant.finished_growing:
		return
	if not _has_shovel():
		return
	plant.remove_plant()
	var reward := _harvest_reward()
	if _store != null and _store.has_method("add_coins"):
		_store.add_coins(reward)
	_message = "Harvested! +%d coins" % reward
	_message_until = Time.get_ticks_msec() / 1000.0 + MESSAGE_SECONDS

func _plant_seed(plant: Plant) -> bool:
	if _player == null or not _has_shovel():
		return false
	var seeds = _player.get("seeds")
	if not (seeds is Array) or seeds.is_empty():
		return false
	var seed = seeds[0]
	if not (seed is PlantBase):
		return false
	plant.plant(seed)
	if not plant.is_planted:
		return false
	seeds.pop_front()
	return true

func _harvest_reward() -> int:
	if _player == null:
		return HARVEST_REWARD
	return HARVEST_REWARD + int(_player.get_meta(HARVEST_BONUS_META, 0))

func _has_shovel() -> bool:
	if _player == null:
		return false
	var weapon = _player.get("current_weapon")
	if not (weapon is BaseWeapon):
		return false
	if int(weapon.get("type")) != BaseWeapon.WeaponType.FARMING:
		return false
	var scene = weapon.get("scene")
	return scene is PackedScene and "shovel" in scene.resource_path.to_lower()

func _seed_count() -> int:
	if _player == null:
		return 0
	var seeds = _player.get("seeds")
	if seeds is Array:
		return seeds.size()
	return 0

func _on_store_coins_changed(amount: int) -> void:
	if hud != null:
		hud.set_currency(amount)

func _on_seed_purchased(_seed: PlantBase) -> void:
	_message = "Cabbage seeds added"
	_message_until = Time.get_ticks_msec() / 1000.0 + MESSAGE_SECONDS
