extends PlayerState
class_name RunningState
const name: String = "running"

const RUNNING_SPEED = 6.0

func enter():
	print("Enter Running")
	player_base_anim.travel("Running")
	audio_manager.play_footsteps(true)
	
func exit():
	audio_manager.stop_footsteps()

func input(event: InputEvent):
	if Input.is_action_just_pressed("jump") and character.is_on_floor():
		switch_state("jump")
		return
	if Input.is_action_just_pressed("interact_with_e") and interact_ray.target:
		switch_state("inter")
	if Input.is_action_just_pressed("interact_with_mouse"):
		# change to attack state depeding on weapon equipped
		if current_weapon.type == BaseWeapon.WeaponType.MELEE:
			switch_state("melee")
			return
		elif current_weapon.type == BaseWeapon.WeaponType.RANGED:
			switch_state("ranged")
			return
		elif current_weapon.type == BaseWeapon.WeaponType.FARMING and interact_ray.target:
			switch_state("farm")
	if Input.is_action_just_pressed("open_store"):
		print("tried switching to shop")
		switch_state("shop")

func process(delta: float):
	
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
