extends PlayerState
class_name InteractState
const name: String = "inter"

func enter():
	print("Enter Interact")
	player_base_anim.travel("Use_Item")
	
func exit():
	pass
	
