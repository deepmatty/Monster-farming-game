extends Node

@export var sky_3d: Node
@export var day_hour: float = 7.0
@export var night_hour: float = 20.0
@export var night_light: Node

@export var sky_dome: Node


@export var day_fog_density: float = 0.002
@export var night_fog_density: float = 0.0599


func _apply_night_fog(is_night: bool) -> void:
	var target_density := night_fog_density if is_night else day_fog_density
	if "fog_density" in sky_dome:
		print("fog density here")
		sky_dome.fog_density = target_density

var is_daytime: bool = true

func toggle_night_lights(day:bool):
	night_light.visible = not day

func _ready() -> void:
	set_daytime(is_daytime)

func toggle_day_night() -> void:
	set_daytime(not is_daytime)


func set_daytime(day: bool) -> void:
	is_daytime = day
	var target_time := day_hour if is_daytime else night_hour
	toggle_night_lights(is_daytime)
	_apply_sky_time(target_time)
	_apply_night_fog(not is_daytime)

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
	if "camera_exposure" in sky_3d:
		sky_3d.camera_exposure = 2.0 if hour == night_hour else 1.0
