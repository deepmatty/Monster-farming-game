extends Node

const HUD_SCENE := preload("res://scenes/ui/hud/HUD.tscn")
const STORE_SCENE := preload("res://scenes/ui/screens/store/store_menu.tscn")
const DEATH_SCENE := preload("res://scenes/ui/screens/death/death_screen.tscn")
const DAMAGE_NUMBERS_SCENE := preload("res://scenes/ui/damage_numbers.tscn")
const INITIAL_DAY := 1
const INITIAL_HOUR := 8.0
const NIGHT_HOUR := 20.0

var _hud = null
var _store = null
var _death_screen = null
var _damage_numbers = null
var _events = null
var _alive_enemies := 0
var _monsters_defeated := 0
var _upgrades_bought := 0
var _coins_spent := 0
var _current_day := INITIAL_DAY

@onready var level: Node = $BaseLevel

func _ready() -> void:
	var enemies := _find_enemies()
	# Add events to listen to player changes
	Events.player_died.connect(_on_player_died)
	#Events.currency_changed.connect(_on_currency_changed)
	
	_ensure_attack_tracks(enemies)
	_swap_ui()
	_setup_hud()
	_wire_enemy_count(enemies)
#	_add_store()
	_add_death_screen()
	_add_damage_numbers(enemies)
	_connect_world_events()
	_wire_wave_manager()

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

#func _add_store() -> void:
#	_store = level.get_node_or_null("UI/StoreMenu")
#	if _store == null:
#		_store = STORE_SCENE.instantiate()
#		add_child(_store)
#	_store.coins_changed.connect(_on_store_coins_changed)
#	_store.coins_spent.connect(_on_store_coins_spent)
#	_store.upgrade_purchased.connect(_on_store_upgrade_purchased)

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

func _on_player_died() -> void:
	var stats := {
		"day": 0,
		"monsters_defeated": 0,
		"upgrades_bought": 0,
		"coins_spent": 0,
		"coins_remaining": 0,
		"time_survived": 0.00,
	}
	_death_screen.call("show_death", stats)

func _on_store_upgrade_purchased(_upgrade_id: String, _level: int) -> void:
	_upgrades_bought += 1

func _connect_world_events() -> void:
	_events = get_node_or_null("/root/Events")
	if _events == null or not _events.has_signal("time_changed"):
		return
	if not _events.time_changed.is_connected(_on_time_changed):
		_events.time_changed.connect(_on_time_changed)
	if not _events.day_night_changed.is_connected(_on_day_night_changed):
		_events.day_night_changed.connect(_on_day_night_changed)

func _on_time_changed(day: int, _hour: float) -> void:
	_current_day = day

func _on_day_night_changed(is_night: bool) -> void:
	var day := _current_day if is_night else _current_day + 1
	_events.time_changed.emit(day, NIGHT_HOUR if is_night else INITIAL_HOUR)

func _exit_tree() -> void:
	if _events == null or not _events.has_signal("time_changed"):
		return
	if _events.time_changed.is_connected(_on_time_changed):
		_events.time_changed.disconnect(_on_time_changed)
	if _events.day_night_changed.is_connected(_on_day_night_changed):
		_events.day_night_changed.disconnect(_on_day_night_changed)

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
