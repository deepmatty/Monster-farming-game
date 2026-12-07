extends PlayerState
class_name FarmState
const name: String = "farm"

var elapsed := 0.0
var hit_done: bool

func enter():
	print("Enter Farming")
	player_hitbox.monitoring = true
	hit_done = false
	player_base_anim.travel("Use_Item")
	audio_manager.play_sfx_at_player(current_weapon.sound)

func exit():
	player_hitbox.monitoring = false
	
func process(delta: float):
	elapsed += delta

	# Slow down while swinging
	#character.velocity.x = move_toward(character.velocity.x, 0, 20 * delta)
	#character.velocity.z = move_toward(character.velocity.z, 0, 20 * delta)

	if not hit_done and (player_base_anim.get_current_node() == "Use_Item"): 
		print("Plant done")
		hit_done = true
		plant_or_harvest()

	if hit_done and (player_base_anim.get_current_node() == "Idle"):
		switch_state("idle")
		return

func plant_or_harvest() -> void:
	for area in player_hitbox.get_overlapping_areas():
		var soil = area.get_parent()
		if soil is Plant:
			var seed = seeds[0] if not seeds.is_empty() else null
			var result = soil.plant_or_harvest(seed)
			if result == Plant.Result.PLANTED:
				seeds.pop_front()
			if result != Plant.Result.NOTHING:
				return
	if seeds.is_empty():
		print("No seeds available!")
	
