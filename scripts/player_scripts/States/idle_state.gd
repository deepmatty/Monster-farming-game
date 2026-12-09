extends PlayerState
class_name IdleState
const name: String = "idle"

func enter():
	print("Enter Idle")
	player_base_anim.travel("Idle")
	
func exit():
	pass
	
func input(event: InputEvent):
	if event.is_action_pressed("open_store"):
		switch_state("shop")
	if Input.is_action_just_pressed("jump"):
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
			
func process(delta: float):

	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (character.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)
	if direction.length() > 0.05:
		switch_state("walking")
		return
	# MERGE-NOTE(wavesystem): bkranz2-uni - added: stop leftover velocity (e.g. after an attack)
	character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta) 
