extends PlayerState
class_name MeleeState
const name: String = "melee"

var hit_bodies: Array = []

func enter():
	print("Entered Melee")
	hit_bodies.clear()
	player_inter_anim.travel("Sword_Slice")
	if not player_animation_tree.animation_finished.is_connected(_on_animation_finished):
		player_animation_tree.animation_finished.connect(_on_animation_finished)

func exit():
	player_hitbox.monitoring = false
	if player_animation_tree.animation_finished.is_connected(_on_animation_finished):
		player_animation_tree.animation_finished.disconnect(_on_animation_finished)

func process(delta: float):
	# Slow down while swinging
	character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta)

# Called from a Call Method track in the animation
func attack() -> void:
	for body in player_hitbox.get_overlapping_bodies():
		if body == character or body in hit_bodies:
			continue
		if body.has_method("take_hit"):
			hit_bodies.append(body)
			body.take_hit()

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Idle":
		switch_state("idle")
