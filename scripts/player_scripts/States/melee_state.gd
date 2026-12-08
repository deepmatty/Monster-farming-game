extends PlayerState
class_name MeleeState
const name: String = "melee"

# TODO: how do i deal with getting hurt while im in melee state
# TODO: fix animation

const HIT_TIME := 0.5    

var hit_bodies: Array = []
var elapsed := 0.0
var hit_done: bool

func enter():
	print("Enter Melee")
	elapsed = 0.0
	hit_done = false
	hit_bodies.clear()
	player_hitbox.monitoring = true
	player_base_anim.travel(current_weapon.attack_animation)
	audio_manager.play_sfx_at_player(current_weapon.sound)

func exit():
	player_hitbox.monitoring = false

func process(delta: float):
	elapsed += delta
	# MERGE-NOTE(wavesystem): bkranz2-uni - added, otherwise velocity was kept and the player slid
	move_with_input(delta, WalkingState.WALKING_SPEED)

	# Slow down while swinging
	#character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	#character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta)

	if not hit_done and (player_base_anim.get_current_node() == current_weapon.attack_animation): 
		print("Hit done")
		hit_done = true
		attack()

	if hit_done and (player_base_anim.get_current_node() == "Idle"):
		switch_state("idle")
		return

func attack() -> void:
	for body in player_hitbox.get_overlapping_bodies():
		if body == character or body in hit_bodies:
			continue
		if body.has_method("take_hit"):
			hit_bodies.append(body)
			body.take_hit(current_weapon.damage)
