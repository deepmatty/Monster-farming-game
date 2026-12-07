@abstract
extends Resource
class_name PlayerState

# MERGE-NOTE(wavesystem): bkranz2-uni - current_health was per state, now proxies player.health (UI/store updated too)
# Shared via the player so every state sees the same health
var current_health: int:
	get: return character.health if character else 0
	set(value):
		if character: character.health = value

var character: CharacterBody3D = null
var head: Node3D = null
var skeleton_3d: Skeleton3D = null
var bone_head: int = 0
var bone_global: Transform3D
var player_animation_tree: AnimationTree = null
var player_base_anim: AnimationNodeStateMachinePlayback = null
var current_weapon: BaseWeapon = null
var direction = Vector3.ZERO
var player_hitbox: Area3D = null
var ranged_hitbox: Area3D = null
var seeds: Array[PlantBase] = []
var audio_manager: AudioManager = null
const lerp_speed = 10


@abstract
func enter()

@abstract
func exit()

func take_hit(damage := 1) -> void:
	current_health = current_health - damage
	print("current_health: " + str(current_health))
	if current_health <= 0:
		print("Tried entering dying")
		switch_state("dying")
		return
	# MERGE-NOTE(wavesystem): bkranz2-uni - removed switch_state("hurt"): no player stagger, attacks keep going
	
func switch_state(state_name: String):
	if character:
		if character.active_state.name != state_name:
			character.active_state.exit()
			character.switch_state(state_name)
			character.active_state.enter()
		

func equip(new_weapon: BaseWeapon):
	print("I equipped current_weapon")#+ "and i equipped" + str(current_weapon))
	current_weapon = new_weapon
	

# MERGE-NOTE(wavesystem): bkranz2-uni - added: steer while attacking, brake when there is no input
func move_with_input(delta: float, speed: float) -> void:
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (character.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)
	character.velocity.x = direction.x * speed
	character.velocity.z = direction.z * speed
