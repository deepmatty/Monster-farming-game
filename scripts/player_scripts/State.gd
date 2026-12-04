@abstract
extends Resource
class_name PlayerState

var current_health: int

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
var ranged_effect: PackedScene = null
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
	switch_state("hurt")
	return
	
func switch_state(state_name: String):
	if character:
		if character.active_state.name != state_name:
			character.active_state.exit()
			character.switch_state(state_name)
			character.active_state.enter()
		

func equip(new_weapon: BaseWeapon):
	print("I equipped current_weapon")#+ "and i equipped" + str(current_weapon))
	current_weapon = new_weapon
	
func change_head_height(delta: float, new_head_height: float):
	# changing height of camera/head depending on the bone
	bone_global = skeleton_3d.global_transform * skeleton_3d.get_bone_global_pose(bone_head)
	#target_head_position = to_local(bone_global.origin) + head_offset
	#head.position = lerp(head.position, target_head_position, lerp_speed * delta)
