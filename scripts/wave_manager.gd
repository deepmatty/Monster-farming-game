class_name WaveManager
extends Node3D

## Spawns enemies in waves. Each wave has more enemies and stronger stats.
## Spawn points are the Node3D children of [member spawn_points].

signal wave_started(wave: int, enemy_count: int)
signal wave_cleared(wave: int)
signal enemy_spawned(enemy: Node)
signal enemy_killed(enemy: Node)
signal monsters_remaining_changed(count: int)

enum Difficulty { EASY, NORMAL, HARD }

## How fast waves scale compared to Normal.
const DIFFICULTY_INTENSITY := {
	Difficulty.EASY: 0.5,
	Difficulty.NORMAL: 1.0,
	Difficulty.HARD: 1.5,
}

@export var difficulty := Difficulty.NORMAL
@export var enemy_scenes: Array[PackedScene] = []
@export var spawn_points: Node3D
@export var base_enemy_count := 3
@export var extra_enemies_per_wave := 2
@export var spawn_interval := 1.0
@export var spawn_radius := 2.0

@export_group("Scaling per wave")
@export var health_growth := 0.25
@export var damage_growth := 0.15
@export var speed_growth := 0.05
@export var max_speed_multiplier := 1.5

var current_wave := 0
var wave_active := false
var _left_to_spawn := 0
var _alive := 0


func start_wave(spawn_delay: float = 0.0) -> void:
	if wave_active:
		return
	if enemy_scenes.is_empty() or _get_spawn_points().is_empty():
		push_warning("WaveManager: enemy_scenes or spawn_points is not set up.")
		return
	current_wave += 1
	wave_active = true
	_left_to_spawn = get_enemy_count(current_wave)
	_alive = 0
	wave_started.emit(current_wave, _left_to_spawn)
	_emit_remaining()
	if spawn_delay > 0.0:
		var wave := current_wave
		await get_tree().create_timer(spawn_delay, false).timeout
		if not is_inside_tree() or wave != current_wave:
			return
	_spawn_wave(current_wave)


func get_enemy_count(wave: int) -> int:
	return base_enemy_count + roundi(extra_enemies_per_wave * get_intensity() * (wave - 1))


func get_intensity() -> float:
	return DIFFICULTY_INTENSITY[difficulty]


func get_remaining() -> int:
	return _left_to_spawn + _alive


func _spawn_wave(wave: int) -> void:
	while _left_to_spawn > 0 and wave == current_wave:
		_left_to_spawn -= 1
		_spawn_enemy(wave)
		if _left_to_spawn > 0:
			await get_tree().create_timer(spawn_interval, false).timeout
			if not is_inside_tree():
				return


func _spawn_enemy(wave: int) -> void:
	var enemy := enemy_scenes.pick_random().instantiate() as Node3D
	_apply_scaling(enemy, wave)
	_alive += 1
	enemy.died.connect(_on_enemy_died.bind(enemy), CONNECT_ONE_SHOT)
	add_child(enemy)
	var point: Node3D = _get_spawn_points().pick_random()
	var offset := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)) * spawn_radius
	enemy.global_position = point.global_position + offset
	enemy_spawned.emit(enemy)


func _apply_scaling(enemy: Node, wave: int) -> void:
	var step := (wave - 1) * get_intensity()
	enemy.max_health = ceili(enemy.max_health * (1.0 + health_growth * step))
	enemy.damage = ceili(enemy.damage * (1.0 + damage_growth * step))
	enemy.speed *= minf(1.0 + speed_growth * step, max_speed_multiplier)


func _on_enemy_died(enemy: Node) -> void:
	_alive = maxi(_alive - 1, 0)
	enemy_killed.emit(enemy)
	_emit_remaining()
	if wave_active and get_remaining() == 0:
		wave_active = false
		wave_cleared.emit(current_wave)


func _emit_remaining() -> void:
	monsters_remaining_changed.emit(get_remaining())


func _get_spawn_points() -> Array[Node]:
	var points: Array[Node] = []
	if spawn_points == null:
		return points
	for child in spawn_points.get_children():
		if child is Node3D:
			points.append(child)
	return points
