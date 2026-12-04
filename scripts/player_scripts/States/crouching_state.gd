extends PlayerState
class_name CrouchingState
const name: String = "crouching"

# TODO: change height of character ideally here but not possible due to delta

const STAND_HEAD_HEIGHT := 1.6   # your Head node's normal local y
const CROUCH_HEAD_HEIGHT := 1.0
const CROUCHING_SPEED = 2.0

func enter():
	print("Enter Crouching")
	player_base_anim.travel("Crouching")
	# add height of player cam

func exit():
	pass
	
func process(delta: float):
	# change head height:
	if Input.is_action_just_pressed("jump") and character.is_on_floor():
		switch_state("jump")
		
	if Input.is_action_just_pressed("interact_with_mouse"):
		# change to attack state depeding on weapon equipped
		if current_weapon.type == BaseWeapon.WeaponType.MELEE:
			switch_state("melee")
			return
		elif current_weapon.type == BaseWeapon.WeaponType.RANGED:
			switch_state("ranged")
			return
	
	if Input.is_action_just_released("crouch"):
		if character.velocity.length() > 0.01:
			switch_state("walking")
		else:
			switch_state("idle")
				
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (character.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)
	if direction:
		character.velocity.x = direction.x * CROUCHING_SPEED
		character.velocity.z = direction.z * CROUCHING_SPEED
	else:
		character.velocity.x = move_toward(character.velocity.x, 0, CROUCHING_SPEED)
		character.velocity.z = move_toward(character.velocity.z, 0, CROUCHING_SPEED)
