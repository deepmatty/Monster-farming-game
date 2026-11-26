extends PlayerState
class_name DyingState
const name: String = "dying"

const DEATH_TIME := 0.4
const DEATH_HEAD_OFFSET := Vector3(0, 0.3, 0)
const DEATH_CAMERA_PITCH := deg_to_rad(75.0)

var time: int

func enter():
	time = DEATH_TIME
	player_inter_anim.travel("Die")
	
func exit():
	pass
	
func process(delta: float):
	time -= delta
	update_death_camera(delta)

func update_death_camera(delta: float) -> void:
	bone_global = skeleton_3d.global_transform * skeleton_3d.get_bone_global_pose(bone_head)
	head.position = lerp(head.position, to_local(bone_global.origin) + DEATH_HEAD_OFFSET, lerp_speed * delta)
	head.rotation.x = lerp_angle(head.rotation.x, DEATH_CAMERA_PITCH, 3.0 * delta)
