extends Control

@export var max_angle_degrees := 12.0
@export var spring_stiffness := 28.0
@export var damping := 6.0
@export var camera_velocity_influence := 0.022
@export var camera_acceleration_influence := 0.0032
@export var camera_smoothing := 12.0
@export var idle_sway_degrees := 0.6
@export var day_night_nudge := 0.5

@onready var clock = $SunMoonClock
@onready var day_label: Label = $DayLabel

var _angle := 0.0
var _angular_velocity := 0.0
var _time := 0.0
var _is_day := true
var _max_angle := 0.0
var _has_camera := false
var _last_camera_position := Vector3.ZERO
var _smoothed_velocity := 0.0
var _last_smoothed_velocity := 0.0

func _ready() -> void:
	_max_angle = deg_to_rad(max_angle_degrees)
	_update_pivot()
	resized.connect(_update_pivot)

func _update_pivot() -> void:
	pivot_offset = Vector2(size.x * 0.5, 0.0)

func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_3d()
	var horizontal_velocity := 0.0
	if camera:
		var camera_position := camera.global_position
		if _has_camera:
			var camera_delta := camera_position - _last_camera_position
			if camera_delta.length() <= 2.0:
				var instant_velocity := camera_delta / maxf(delta, 0.0001)
				horizontal_velocity = instant_velocity.dot(camera.global_transform.basis.x.normalized())
		_last_camera_position = camera_position
		_has_camera = true
	else:
		_has_camera = false

	var blend := 1.0 - exp(-camera_smoothing * delta)
	_smoothed_velocity = lerpf(_smoothed_velocity, horizontal_velocity, blend)
	var acceleration := (_smoothed_velocity - _last_smoothed_velocity) / maxf(delta, 0.0001)
	_last_smoothed_velocity = _smoothed_velocity

	var idle := sin(_time * 1.7) * deg_to_rad(idle_sway_degrees)
	var drive := _smoothed_velocity * camera_velocity_influence + acceleration * camera_acceleration_influence
	var target := clampf(drive + idle, -_max_angle, _max_angle)

	_angular_velocity += (target - _angle) * spring_stiffness * delta
	_angular_velocity *= exp(-damping * delta)
	_angle += _angular_velocity * delta
	_angle = clampf(_angle, -_max_angle, _max_angle)
	rotation = _angle

func set_day(day: int) -> void:
	day_label.text = "Day %d" % day

func set_day_night(is_day: bool, animate: bool = true) -> void:
	var changed := is_day != _is_day
	_is_day = is_day
	#clock.set_day_night(is_day, animate)
	if changed and animate:
		_angular_velocity += day_night_nudge * (1.0 if is_day else -1.0)
