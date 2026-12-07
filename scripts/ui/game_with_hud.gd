extends Node

const HUD_SCENE := preload("res://scenes/ui/hud/HUD.tscn")
const STORE_SCENE := preload("res://scenes/ui/screens/store/store_menu.tscn")
const DEATH_SCENE := preload("res://scenes/ui/screens/death/death_screen.tscn")
const DAMAGE_NUMBERS_SCENE := preload("res://scenes/ui/damage_numbers.tscn")
const BONUS_MAX_HEALTH_META := "bonus_max_health"
const INITIAL_DAY := 1
const INITIAL_HOUR := 8.0

var _hud = null
var _store = null
var _death_screen = null
var _damage_numbers = null
var _events = null
var _player = null
var _alive_enemies := 0
var _last_health := -1.0
var _last_max_health := -1.0
var _poll_health := true
var _death_shown := false
var _elapsed_seconds := 0.0
var _monsters_defeated := 0
var _upgrades_bought := 0
var _coins_spent := 0
var _current_day := INITIAL_DAY

@onready var level: Node = $BaseLevel

func _ready() -> void:
	var enemies := _find_enemies()
	_ensure_attack_tracks(enemies)
	_swap_ui()
	_setup_hud()
	_wire_health()
	_wire_enemy_count(enemies)
	_add_store()
	_add_death_screen()
	_add_damage_numbers(enemies)
	_connect_world_events()
	_wire_wave_manager()

func _process(delta: float) -> void:
	if _poll_health:
		_sync_player_health()
	if not _death_shown:
		_elapsed_seconds += delta
		_check_player_death()

func _find_enemies() -> Array[Node]:
	var result: Array[Node] = []
	_collect_enemies(level, result)
	return result

func _collect_enemies(node: Node, result: Array[Node]) -> void:
	for child in node.get_children():
		if child.has_signal("died"):
			result.append(child)
		_collect_enemies(child, result)

func _swap_ui() -> void:
	var old_ui := level.get_node_or_null("UI")
	if old_ui != null and old_ui.get_node_or_null("Hud") != null:
		return
	if old_ui != null:
		old_ui.queue_free()
	var hud := HUD_SCENE.instantiate()
	level.add_child(hud)
	hud.name = "HUD"

func _setup_hud() -> void:
	_hud = level.get_node_or_null("HUD")
	if _hud == null:
		_hud = level.get_node_or_null("UI/Hud")
	if _hud == null:
		return
	_hud.call("set_time", INITIAL_DAY, INITIAL_HOUR)

func _add_store() -> void:
	_store = level.get_node_or_null("UI/StoreMenu")
	if _store == null:
		_store = STORE_SCENE.instantiate()
		add_child(_store)
	_store.coins_changed.connect(_on_store_coins_changed)
	_store.coins_spent.connect(_on_store_coins_spent)
	_store.upgrade_purchased.connect(_on_store_upgrade_purchased)

func _add_death_screen() -> void:
	_death_screen = DEATH_SCENE.instantiate()
	add_child(_death_screen)

func _add_damage_numbers(enemies: Array[Node]) -> void:
	_damage_numbers = DAMAGE_NUMBERS_SCENE.instantiate()
	level.add_child(_damage_numbers)
	_damage_numbers.call("track_enemies", enemies)

func _on_store_coins_changed(amount: int) -> void:
	if _hud != null:
		_hud.call("set_currency", amount)

func _on_store_coins_spent(amount: int) -> void:
	_coins_spent += amount

func _on_store_upgrade_purchased(_upgrade_id: String, _level: int) -> void:
	_upgrades_bought += 1

func _connect_world_events() -> void:
	_events = get_node_or_null("/root/Events")
	if _events == null or not _events.has_signal("time_changed"):
		return
	if not _events.time_changed.is_connected(_on_time_changed):
		_events.time_changed.connect(_on_time_changed)

func _on_time_changed(day: int, _hour: float) -> void:
	_current_day = day

func _exit_tree() -> void:
	if _events == null or not _events.has_signal("time_changed"):
		return
	if _events.time_changed.is_connected(_on_time_changed):
		_events.time_changed.disconnect(_on_time_changed)

func _check_player_death() -> void:
	if _death_screen == null:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		return
	var active_state = _player.get("active_state")
	if active_state == null:
		return
	if str(active_state.name) != "dead":
		return
	_show_death()

func _show_death() -> void:
	_death_shown = true
	var coins_remaining := 0
	if _store != null:
		coins_remaining = int(_store.get_coins())
	var stats := {
		"day": _current_day,
		"monsters_defeated": _monsters_defeated,
		"upgrades_bought": _upgrades_bought,
		"coins_spent": _coins_spent,
		"coins_remaining": coins_remaining,
		"time_survived": _elapsed_seconds,
	}
	_death_screen.call("show_death", stats)

func _wire_health() -> void:
	if _hud == null:
		return
	_player = get_tree().get_first_node_in_group("player")
	if _player != null and _player.has_signal("health_changed"):
		_poll_health = false
		if not _player.health_changed.is_connected(_on_player_health_changed):
			_player.health_changed.connect(_on_player_health_changed)
	_sync_player_health(true)

func _sync_player_health(force := false) -> void:
	if _hud == null:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player")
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
	_hud.call("set_health", current, maximum)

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

func _on_player_health_changed(current: float, maximum: float) -> void:
	if _hud != null:
		_hud.call("set_health", current, maximum)
	_last_health = current
	_last_max_health = maximum

func _wire_enemy_count(enemies: Array[Node]) -> void:
	_alive_enemies = enemies.size()
	_update_monster_counter()
	for enemy in enemies:
		if not enemy.died.is_connected(_on_enemy_died):
			enemy.died.connect(_on_enemy_died)

func _update_monster_counter() -> void:
	if _hud == null:
		return
	_hud.call("set_monsters_remaining", _alive_enemies)

func _on_enemy_died() -> void:
	_alive_enemies = maxi(_alive_enemies - 1, 0)
	_monsters_defeated += 1
	_update_monster_counter()

# MERGE-NOTE(wavesystem): jorge - added: wave signals feed the monster counter
func _wire_wave_manager() -> void:
	var wave_manager := level.find_child("WaveManager", true, false) as WaveManager
	if wave_manager == null:
		return
	wave_manager.enemy_spawned.connect(_on_wave_enemy_spawned)
	wave_manager.enemy_killed.connect(_on_wave_enemy_killed)
	wave_manager.monsters_remaining_changed.connect(_on_wave_monsters_remaining_changed)

func _on_wave_enemy_spawned(enemy: Node) -> void:
	var spawned: Array[Node] = [enemy]
	_ensure_attack_tracks(spawned)

func _on_wave_enemy_killed(_enemy: Node) -> void:
	_monsters_defeated += 1

func _on_wave_monsters_remaining_changed(count: int) -> void:
	_alive_enemies = count
	_update_monster_counter()

func _ensure_attack_tracks(enemies: Array[Node]) -> void:
	for enemy in enemies:
		var anim := enemy.get("anim") as AnimationPlayer
		if anim == null:
			continue
		var library: AnimationLibrary = anim.get_animation_library(&"warrior")
		if library == null:
			continue
		var attack_animation: Animation = library.get_animation(&"Melee_1H_Attack_Chop")
		if attack_animation == null:
			continue
		var has_track := false
		for i in range(attack_animation.get_track_count()):
			if attack_animation.track_get_type(i) != Animation.TYPE_METHOD:
				continue
			if attack_animation.track_get_path(i) != NodePath("."):
				continue
			for k in range(attack_animation.track_get_key_count(i)):
				var key: Dictionary = attack_animation.track_get_key_value(i, k)
				if key.get("method") == &"attack":
					has_track = true
		if has_track:
			continue
		var track := attack_animation.add_track(Animation.TYPE_METHOD)
		attack_animation.track_set_path(track, NodePath("."))
		var attack_time := minf(attack_animation.length * 0.45, maxf(attack_animation.length - 0.05, 0.05))
		attack_animation.track_insert_key(track, attack_time, {"method": &"attack", "args": []})
