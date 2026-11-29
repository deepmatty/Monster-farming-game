extends PlayerState
class_name MeleeState
const name: String = "melee"

var hit_bodies: Array = []
var HIT_TIME = 0.5

func enter():
	print("Entered Melee")
	hit_bodies.clear()
	player_inter_anim.travel(current_weapon.attack_animation)
	attack()
	
func exit():
	pass
	
func process(delta: float):
	# Slow down while swinging
	character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta)
	if player_inter_anim.get_current_node() == "Idle":
		switch_state("idle")
		

func _swing() -> void:
	await character.get_tree().create_timer(HIT_TIME / player_inter_anim.speed_scale).timeout
	attack()

func attack() -> void:
	for body in player_hitbox.get_overlapping_bodies():
		if body == character or body in hit_bodies:
			continue
		if body.has_method("take_hit"):
			hit_bodies.append(body)
			body.take_hit()
