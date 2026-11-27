extends PlayerState
class_name IdleState
const name: String = "idle"

func enter():
	print("Enter Idle")
	player_base_anim.travel("Idle")
	
func exit():
	pass
	
func process(delta: float):
	if Input.is_action_just_pressed("jump"): #and character.is_on_floor():
		switch_state("jump")
		return
	if Input.is_action_just_pressed("interact"):
		# ranged needs to be added her if added 
		switch_state("melee")
		return
	if Input.is_action_just_pressed("crouch"):
		switch_state("crouching")
		return
	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (character.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)
	if direction.length() > 0.05:
		switch_state("walking")
		return 
