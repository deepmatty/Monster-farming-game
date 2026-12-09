extends PlayerState
class_name FarmState
const name: String = "farm"

var hit_done: bool

func enter():
	print("Enter Farming")
	player_hitbox.monitoring = true
	hit_done = false
	player_base_anim.travel("Use_Item")
	audio_manager.play_sfx_at_player(current_weapon.sound)

func exit():
	player_hitbox.monitoring = false
	# ends all farming related prompts
	Events.interaction_prompt_hidden.emit()
	
func process(delta: float):

	# Slow down while using shovel
	character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta)

	if not hit_done and (player_base_anim.get_current_node() == "Use_Item"): 
		print("Plant done")
		hit_done = true
		plant_or_harvest()

	if hit_done and (player_base_anim.get_current_node() == "Idle"):
		switch_state("idle")
		return

func plant_or_harvest() -> void:
	var next_seed = character.current_seed
	var target = interact_ray.target
	if target == null:
		return
	var dic = interact_ray.target.interact(next_seed)
	if dic.used_seed:
		character.used_seed()
	elif dic.price > 0: 
		character.add_coins(dic.price)
	print("got msg: " + dic.message) 
	Events.interaction_prompt_requested.emit(dic.message, BUTTON_BROWN)
