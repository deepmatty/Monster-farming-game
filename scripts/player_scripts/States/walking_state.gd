extends PlayerState
class_name WalkingState
const name: String = "walking"

const WALKING_SPEED = 4.0

func enter():
	print("Enter Walking")
	player_base_anim.travel("Walking")
	audio_manager.play_footsteps()
	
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
		if Input.is_action_pressed("sprint"):
			switch_state("running")
			return
		
		character.velocity.x = direction.x * WALKING_SPEED
		character.velocity.z = direction.z * WALKING_SPEED
