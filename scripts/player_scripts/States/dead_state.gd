extends PlayerState
class_name DeadState
const name: String = "dead"

func enter():
	print("Enter Dead")
	Events.player_died.emit()
	

func exit():
	pass
	
