extends PlayerState
class_name JumpState
const name: String = "jump"

const JUMP_VELOCITY = 4.5


func enter():
	print("Enter Jump")
	character.velocity.y = JUMP_VELOCITY
	player_base_anim.travel("Jump")
	
func exit():
	player_base_anim.travel("Jump_Land")
	audio_manager.play_footsteps()
	
func process(delta: float):
	if character.is_on_floor() and character.velocity.y <= 0:
		switch_state("idle")
		return
	
	
