extends Node3D

var is_night: bool = false
@export var day_night: Node
@export var wave_manager: WaveManager
@export var sfx_light_switch: AudioStreamPlayer 
@export var switch_animation: AnimationPlayer

var plants: Array[Plant] 

func _ready() -> void:
	if wave_manager:
		wave_manager.wave_cleared.connect(_on_wave_cleared)
	_collect_plants.call_deferred()

func _collect_plants() -> void:
	# get all plants in level
	plants.assign(get_tree().get_nodes_in_group("plants"))


func interact()-> void:
	if day_night and day_night.has_method("set_daytime"):
		if is_night:
			# the night only ends once the wave is cleared
			if wave_manager and wave_manager.wave_active:
				return
			_set_night(false)

		else:
			_set_night(true)
			if wave_manager:
				# let the sky finish turning to night before monsters show up
				var delay = day_night.get("transition_time")
				wave_manager.start_wave(delay if delay != null else 0.0)
	else:
		print("error: check if day_night node is connected to DayNightController")

func get_interaction_prompt() -> String:
	if wave_manager == null:
		return "[E] Interact"
	if wave_manager.wave_active:
		return "Defeat all monsters (%d left)" % wave_manager.get_remaining()
	if is_night:
		return "[E] Start the day"
	return "[E] Start wave %d" % (wave_manager.current_wave + 1)

func _on_wave_cleared(_wave: int) -> void:
	if is_night:
		_set_night(false)

func _set_night(night: bool) -> void:
	var state_changed := night != is_night
	
	if not night:
		# every plant possible in the world 
		for plant in plants:
			plant.new_day()
	is_night = night
	day_night.set_daytime(not night)
	
	if state_changed:
		print("Emitting day_night_changed -> is_night=", is_night)
		Events.day_night_changed.emit(is_night)
		if sfx_light_switch:
			sfx_light_switch.play()
		if night:
			switch_animation.play("rotate_switch")
		else:
			switch_animation.play_backwards("rotate_switch")
