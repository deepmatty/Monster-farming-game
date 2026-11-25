@abstract
extends Resource
class_name PlayerState

var character: CharacterBody3D = null
var head: Node3D = null
var skeleton_3d: Skeleton3D = null
var bone_head: int = 0
var player_animation_tree: AnimationTree = null
var player_state_machine: AnimationNodeStateMachinePlayback = null
var direction = Vector3.ZERO
const lerp_speed = 10

@abstract
func enter()

@abstract
func exit()

func switch_state(state_name: String):
	if character:
		if character.active_state.name != state_name:
			character.active_state.exit()
			character.switch_state(state_name)
			character.active_state.enter()
		
