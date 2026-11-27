extends Node3D

@onready var sky_3d: Sky3D = $Sky3D

# Called when the node enters the scene tree for the first time.
const DAY_START: float = 5.5
const NIGHT_START: float = 20.0

const JUMP_TO_DAY: float = 5.5
const JUMP_TO_NIGHT: float = 20.0

func _on_toggle_button_pressed() -> void:
	var is_current_day : bool = sky_3d.current_time >= DAY_START and sky_3d.cu

	if is_current_day:
		sky_3d.current_time = JUMP_TO_NIGHT
	else: 
		sky_3d.current_time = JUMP_TO_DAY
