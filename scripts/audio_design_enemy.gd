extends Node3D
class_name AudioManagerEnemy

@onready var fighting_player: AudioStreamPlayer3D = $FightingPlayer
@onready var general_player: AudioStreamPlayer3D = $GeneralPlayer



func play_fight():
	fighting_player.play()
	
	
	# TODO: add background noise for enemies
func play_back_noise():
	general_player.play()
