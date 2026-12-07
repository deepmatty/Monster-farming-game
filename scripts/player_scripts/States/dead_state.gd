extends PlayerState
class_name DeadState
const name: String = "dead"

signal show_died()

# TODO: add death screen
# TODO: add return to checkpoint
func enter():
	print("Enter Dead")
	show_died.emit()
	

func exit():
	pass
	
