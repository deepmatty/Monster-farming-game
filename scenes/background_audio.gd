extends Node3D
@export var sfx_transition_to_night: AudioStreamPlayer
@export var day_bg_audio: AudioStreamPlayer
@export var night_bg_audio: AudioStreamPlayer
@export var sfx_transition_to_day: AudioStreamPlayer

var night: bool = false #the game starts with daytime

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Background Audio is active")
	Events.day_night_changed.connect(_on_day_night_changed)
	_play_bg_track(night)

func _on_day_night_changed(is_night: bool) -> void:
	print("Received signal, is_night= ", is_night)
	var state_changed := is_night != night
	night = is_night
	print("State changed= ", state_changed)
	if state_changed:
		var transition_player: AudioStreamPlayer = _play_transition(is_night)
		if transition_player and transition_player.stream and transition_player.playing:
			await transition_player.finished
		
	_play_bg_track(is_night)


func _play_bg_track(is_night: bool) -> void:
	if is_night:
		if day_bg_audio and day_bg_audio.playing:
			day_bg_audio.stop()
		if night_bg_audio and night_bg_audio.stream and not night_bg_audio.playing:
			night_bg_audio.play()
	else:
		if night_bg_audio and night_bg_audio.playing:
			night_bg_audio.stop()
		if day_bg_audio and day_bg_audio.stream and not day_bg_audio.playing:
			day_bg_audio.play()
	
func _play_transition(is_night: bool):
	if is_night:
		if day_bg_audio and day_bg_audio.playing:
			day_bg_audio.stop()
		sfx_transition_to_night.play()
		return sfx_transition_to_night
	else:
		if night_bg_audio and night_bg_audio.playing:
			night_bg_audio.stop()
		sfx_transition_to_day.play()
		return sfx_transition_to_day
