extends Control

const TRANSITION_TIME := 0.25
const GHOST_DELAY := 0.18
const GHOST_TIME := 0.45
const LOW_HEALTH_RATIO := 0.25

@onready var frame: TextureRect = $Frame
@onready var ghost_fill: TextureProgressBar = $GhostFill
@onready var fill: TextureProgressBar = $Fill
@onready var heart: TextureRect = $Heart
@onready var health_label: Label = $HealthLabel

var _health_tween: Tween
var _ghost_tween: Tween
var _flash_tween: Tween
var _pulse_tween: Tween
var _last_health := -1.0
var _is_low := false

func _ready() -> void:
	heart.pivot_offset = heart.size * 0.5
	set_health(fill.value, fill.max_value, false)

func set_health(current: float, maximum: float, animate: bool = true) -> void:
	print("set_health: ", current, " / ", maximum)
	maximum = maxf(maximum, 1.0)
	current = clampf(current, 0.0, maximum)
	var previous := fill.value
	var took_damage := _last_health >= 0.0 and current < _last_health
	_last_health = current

	fill.max_value = maximum
	ghost_fill.max_value = maximum
	health_label.text = "%d / %d" % [roundi(current), roundi(maximum)]

	if _health_tween and _health_tween.is_valid():
		_health_tween.kill()
	if animate:
		_health_tween = create_tween()
		_health_tween.tween_property(fill, "value", current, TRANSITION_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		fill.value = current

	if took_damage and animate:
		_start_ghost(previous, current)
		_flash_damage()
	else:
		_stop_ghost(current)

	_set_low_health(current / maximum)

func _start_ghost(from_value: float, to_value: float) -> void:
	if _ghost_tween and _ghost_tween.is_valid():
		_ghost_tween.kill()
	ghost_fill.value = from_value
	_ghost_tween = create_tween()
	_ghost_tween.tween_interval(GHOST_DELAY)
	_ghost_tween.tween_property(ghost_fill, "value", to_value, GHOST_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _stop_ghost(value: float) -> void:
	if _ghost_tween and _ghost_tween.is_valid():
		_ghost_tween.kill()
	ghost_fill.value = value

func _flash_damage() -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	frame.modulate = Color(1.0, 0.62, 0.62, 1.0)
	heart.modulate = Color(1.0, 0.62, 0.62, 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(frame, "modulate", Color.WHITE, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_flash_tween.parallel().tween_property(heart, "modulate", Color.WHITE, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _set_low_health(low: bool) -> void:
	if low == _is_low:
		return
	_is_low = low
	if _pulse_tween and _pulse_tween.is_valid():
		_pulse_tween.kill()
	heart.scale = Vector2.ONE
	if not low:
		return
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(heart, "scale", Vector2(1.12, 1.12), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.tween_property(heart, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
