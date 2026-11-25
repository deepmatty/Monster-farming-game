extends PlayerState
class_name StateJump
const name: String = "jump"

const JUMP_VELOCITY = 4.5


func enter():
	character.velocity.y = JUMP_VELOCITY
	player_state_machine.travel("Jump")
	
func exit():
	player_state_machine.travel("Jump_End")
	
func process(delta: float):
	if character.is_on_floor():
		switch_state("idle")
	character.velocity += character.get_gravity() * delta
	
