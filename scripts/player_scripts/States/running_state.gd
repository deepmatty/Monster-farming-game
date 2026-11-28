extends PlayerState
class_name RunningState
const name: String = "running"

const RUNNING_SPEED = 6.0

func enter():
	print("Enter Running")
	player_base_anim.travel("Running")
	
func exit():
	pass
	
func process(delta: float):
	if Input.is_action_just_pressed("jump") and character.is_on_floor():
		switch_state("jump")
		return
	if Input.is_action_just_pressed("interact"):
		# ranged needs to be added her if added 
		switch_state("melee")
		return

	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (character.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)
	if direction.length() < 0.01 and character.velocity.length() < 0.1:
		switch_state("idle")
		return
	else:
		if Input.is_action_just_released("sprint"):
			switch_state("walking")
			return
		character.velocity.x = direction.x * RUNNING_SPEED
		character.velocity.z = direction.z * RUNNING_SPEED
