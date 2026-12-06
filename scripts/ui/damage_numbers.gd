extends Node3D

const LIFETIME := 0.8
const RISE_HEIGHT := 0.9
const FONT_SIZE := 48
const PIXEL_SIZE := 0.006

var _level: Node = null
var _last_health := {}
var _tracked := {}

func _ready() -> void:
	_level = get_parent()
	get_tree().node_added.connect(_on_node_added)

func _exit_tree() -> void:
	var tree := get_tree()
	if tree != null and tree.node_added.is_connected(_on_node_added):
		tree.node_added.disconnect(_on_node_added)

func track_enemies(enemies: Array[Node]) -> void:
	for enemy in enemies:
		_track_enemy(enemy)

func _on_node_added(node: Node) -> void:
	if _level == null or not _level.is_ancestor_of(node):
		return
	_track_enemy(node)

func _track_enemy(enemy: Node) -> void:
	if not is_instance_valid(enemy) or not enemy.has_signal("health_changed"):
		return
	var health_value = enemy.get("health")
	if health_value == null:
		return
	var id := enemy.get_instance_id()
	if _tracked.has(id):
		return
	_tracked[id] = true
	_last_health[id] = int(health_value)
	enemy.health_changed.connect(_on_enemy_health_changed.bind(enemy))
	enemy.tree_exiting.connect(_on_enemy_exiting.bind(id))

func _on_enemy_exiting(id: int) -> void:
	_tracked.erase(id)
	_last_health.erase(id)

func _on_enemy_health_changed(current: int, _maximum: int, enemy: Node) -> void:
	if not is_instance_valid(enemy):
		return
	var id := enemy.get_instance_id()
	if not _last_health.has(id):
		_last_health[id] = current
		return
	var previous: int = _last_health[id]
	_last_health[id] = current
	var amount := previous - current
	if amount <= 0:
		return
	_spawn_number(amount, enemy.global_position + Vector3(0, 2.1, 0))

func _spawn_number(amount: int, world_position: Vector3) -> void:
	var label := Label3D.new()
	label.text = str(amount)
	label.font_size = FONT_SIZE
	label.pixel_size = PIXEL_SIZE
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.outline_size = 10
	label.modulate = Color(1.0, 0.86, 0.28, 1.0)
	label.outline_modulate = Color(0.12, 0.04, 0.01, 0.9)
	label.render_priority = 2
	label.scale = Vector3.ONE * 0.65
	add_child(label)
	label.global_position = world_position + Vector3(randf_range(-0.18, 0.18), 0.0, randf_range(-0.18, 0.18))
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "global_position", label.global_position + Vector3.UP * RISE_HEIGHT, LIFETIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "scale", Vector3.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, LIFETIME).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(label.queue_free)
