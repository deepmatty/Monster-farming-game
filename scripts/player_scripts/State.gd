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
var player_inter_anim: AnimationNodeStateMachinePlayback = null
var direction = Vector3.ZERO
var player_hitbox: Area3D = null
const lerp_speed = 10


@abstract
func enter()

@abstract
func exit()

func take_hit(damage := 1) -> void:
	current_health = max(current_health - damage, 0)
	if current_health == 0:
		switch_state("dying")
	switch_state("hurt")
	
	
func switch_state(state_name: String):
	if character:
		if character.active_state.name != state_name:
			character.active_state.exit()
			character.switch_state(state_name)
			character.active_state.enter()
		
#func change_head_height():
	
	
