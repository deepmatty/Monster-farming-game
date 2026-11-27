extends PlayerState
class_name HurtState
const name: String = "hurt"

const HURT_TIME := 0.4
var timer := 0.0

func enter():
	print("Enter Hurt")
	#health_changed.emit(health, FULL_HEARTS)
	timer = HURT_TIME
	#player_inter_anim.travel("Hurt")

func exit():
	pass

func process(delta: float):
	timer -= delta

	# Let knockback fade out instead of full control
	#character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	#character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta)

	if timer <= 0:
		switch_state("idle")
		return
