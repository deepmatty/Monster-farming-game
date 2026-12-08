extends PlayerState
class_name InteractState
const name: String = "inter"

var hit_done = false

func enter():
	print("Enter Interact")
	interact_ray.target.interact()
	player_base_anim.travel("Use_Item")
	
func exit():
	pass
	
func process(delta: float):
	#elapsed += delta

	# Slow down while swinging
	#character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	#character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta)

	if not hit_done and (player_base_anim.get_current_node() == "Use_Item"): 
		print("Plant done")
		hit_done = true

	if hit_done and (player_base_anim.get_current_node() == "Idle"):
		switch_state("idle")
		return
