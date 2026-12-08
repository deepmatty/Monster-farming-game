extends Node

@export var sky_3d: Node
@export var day_hour: float = 7.0
@export var night_hour: float = 20.0
@export var night_light: Node

@export var sky_dome: Node


@export var day_fog_density: float = 0.002
@export var night_fog_density: float = 0.0599
# MERGE-NOTE(wavesystem): Thu Anh Ma - added exports + smooth day/night transition below; set_daytime() got an animate param
@export var day_exposure: float = 1.0
@export var night_exposure: float = 2.0
## Seconds the sky takes to move between day and night. 0 = instant.
@export var transition_time: float = 4.0
## Hours before night_hour / day_hour where fog, exposure and lights fade.
@export var twilight_hours: float = 2.0

var _transition_tween: Tween


func _apply_night_fog(is_night: bool) -> void:
	var target_density := night_fog_density if is_night else day_fog_density
	if "fog_density" in sky_dome:
		print("fog density here")
		sky_dome.fog_density = target_density

var is_daytime: bool = true

func toggle_night_lights(day:bool):
	night_light.visible = not day

func _ready() -> void:
	set_daytime(is_daytime, false)

func toggle_day_night() -> void:
	set_daytime(not is_daytime)


func set_daytime(day: bool, animate: bool = true) -> void:
	is_daytime = day
	var target_time := day_hour if is_daytime else night_hour
	if _transition_tween:
		_transition_tween.kill()
	if not animate or transition_time <= 0.0:
		toggle_night_lights(is_daytime)
		_apply_sky_time(target_time)
		_apply_exposure(day_exposure if is_daytime else night_exposure)
		_apply_night_fog(not is_daytime)
		return

	# always move forward in time so the sky passes through sunset/sunrise
	var start_time := _get_sky_time()
	var end_time := target_time
	if end_time < start_time:
		end_time += 24.0
	# skip the bright midday so the evening transition starts in the late afternoon
	if not is_daytime:
		start_time = maxf(start_time, night_hour - twilight_hours - 1.0)
	_transition_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transition_tween.tween_method(_apply_transition_time, start_time, end_time, transition_time)

# fog, exposure and lights follow the clock so they only change around sunset/sunrise
func _apply_transition_time(time: float) -> void:
	var hour := fmod(time, 24.0)
	_apply_sky_time(hour)
	var darkness := _darkness_at(hour)
	_apply_exposure(lerpf(day_exposure, night_exposure, darkness))
	if "fog_density" in sky_dome:
		sky_dome.fog_density = lerpf(day_fog_density, night_fog_density, darkness)
	toggle_night_lights(darkness < 0.5)

func _darkness_at(hour: float) -> float:
	var dusk_start := night_hour - twilight_hours
	var dawn_start := day_hour - twilight_hours
	if hour >= day_hour and hour <= dusk_start:
		return 0.0
	if hour > dusk_start and hour < night_hour:
		return smoothstep(dusk_start, night_hour, hour)
	if hour > dawn_start and hour < day_hour:
		return 1.0 - smoothstep(dawn_start, day_hour, hour)
	return 1.0

func _get_sky_time() -> float:
	if not sky_3d:
		return 0.0
	if "current_time" in sky_3d:
		return sky_3d.current_time
	if "time_of_day" in sky_3d and sky_3d.time_of_day:
		return sky_3d.time_of_day.current_time
	var tod := sky_3d.get_node_or_null("TimeOfDay")
	if tod and "current_time" in tod:
		return tod.current_time
	return 0.0

func _apply_exposure(value: float) -> void:
	if sky_3d and "camera_exposure" in sky_3d:
		sky_3d.camera_exposure = value

func _apply_sky_time(hour: float) -> void:
	if not sky_3d:
		push_warning("Sky3D reference is not assigned.")
		return

	# Sky3D exposes current_time directly or via its TimeOfDay sub-node depending on version/setup
	if "current_time" in sky_3d:
		sky_3d.current_time = hour
	elif "time_of_day" in sky_3d and sky_3d.time_of_day:
		sky_3d.time_of_day.current_time = hour
	else:
		var tod := sky_3d.get_node_or_null("TimeOfDay")
		if tod and "current_time" in tod:
			tod.current_time = hour
