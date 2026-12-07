extends PlayerState
class_name RangedState
const name: String = "ranged"

var hit_bodies: Array = []
var elapsed := 0.0
var hit_done: bool
const HIT_TIME = 0.5
const ATTACK_TIME = 1
const RANGE_ANGLE := 30.0 


func enter():
	print("Enter Ranged")
	elapsed = 0.0
	hit_done = false
	hit_bodies.clear()
	ranged_hitbox.monitoring = true
	print("Do animation " + str(current_weapon.attack_animation))
	player_base_anim.travel(current_weapon.attack_animation)
	audio_manager.play_sfx_at_player(current_weapon.sound)
	
func exit():
	ranged_hitbox.monitoring = false

func process(delta: float):
	elapsed += delta
	# MERGE-NOTE(wavesystem): bkranz2-uni - added, otherwise velocity was kept and the player slid
	move_with_input(delta, WalkingState.WALKING_SPEED)
	
	if not hit_done and (player_base_anim.get_current_node() == current_weapon.attack_animation): 
		hit_done = true
		attack()

	if hit_done and (player_base_anim.get_current_node() == "Idle"):
		switch_state("idle")
		return

# uses a squere and a angle to check the if the body is the the cone
func attack() -> void:
	var forward := -character.global_transform.basis.z
	for body in ranged_hitbox.get_overlapping_bodies():
		if body == character or body in hit_bodies:
			continue
		var to_body := (body.global_position - character.global_position).normalized()
		if forward.angle_to(to_body) <= deg_to_rad(RANGE_ANGLE) and body.has_method("take_ranged_hit"):
			hit_bodies.append(body)
			body.take_ranged_hit(character.global_position, current_weapon.damage)
			
