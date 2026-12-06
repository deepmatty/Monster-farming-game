extends Node3D
class_name AudioManager 

@onready var sfx_player: AudioStreamPlayer3D = $SFXPlayer
@onready var music_player: AudioStreamPlayer3D = $MusicPlayer
@onready var foot_step_timer: Timer = $FootSteps/FootStepTimer
@onready var foot_steps_player: AudioStreamPlayer3D = $FootSteps/FootStepsPlayer


func _ready() -> void:
	sfx_player.bus = "SoundEffect"
	music_player.bus = "Music"
	foot_steps_player.bus = "Background"
	foot_step_timer.timeout.connect(foot_steps_player.play)
	
func play_sfx_at_player(sound_effect: AudioStream):
	sfx_player.stream = sound_effect
	sfx_player.play()
	
func change_music(new_music: AudioStream):
	if music_player.stream == new_music and music_player.playing:
		return
	music_player.stream = new_music
	music_player.play()

func play_footsteps():
	if foot_step_timer.is_stopped():
		foot_steps_player.play() 
		foot_step_timer.start()
		
func stop_footsteps():
	foot_step_timer.stop()
