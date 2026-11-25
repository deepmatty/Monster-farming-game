extends CharacterBody3D
 
const MOUSE_SENS = 0.2

@onready var head: Node3D = $Head
@onready var skeleton_3d: Skeleton3D = $Rig_Medium/Skeleton3D
@onready var bone_head: int = skeleton_3d.find_bone("head")
@onready var player_animation_tree: AnimationTree = $PlayerStateMachine
@onready var player_state_machine: AnimationNodeStateMachinePlayback = player_animation_tree.get("parameters/BasicMovement/playback")

# States
@export var states: Array[PlayerState] = []
var state_name_dict: Dictionary[String,PlayerState] = {}
var active_state: PlayerState = null

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x*MOUSE_SENS))
		head.rotate_x(deg_to_rad(-event.relative.y*MOUSE_SENS))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))
	if active_state.has_method("input"):
		active_state.input(event)

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	for state in states:
		state.character = self
		state.head = head
		state.skeleton_3d = skeleton_3d
		state.bone_head = bone_head
		state.player_animation_tree = player_animation_tree
		state.player_state_machine = player_state_machine
		state_name_dict[state.name] = state
	active_state = states[0]
	active_state.enter()

func switch_state(state_name: String):
	active_state = state_name_dict[state_name]

func _physics_process(delta: float) -> void:
	if is_dead:
		update_death_camera(delta)
		return
	if active_state.has_method("process"):
		active_state.process(delta)
	move_and_slide()


signal health_changed(current: int, maximum: int)
signal died

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area3D = $Hitbox

const WALKING_SPEED = 4.0
const RUNNING_SPEED = 6.0
const CROUCH_SPEED = 2.0

const JUMP_VELOCITY = 4.5
const FULL_HEARTS = 24
const DEATH_HEAD_OFFSET := Vector3(0, 0.3, 0)
const DEATH_CAMERA_PITCH := deg_to_rad(75.0)

var current_speed = 5.0
var target_head_position: Vector3
var bone_global: Transform3D

var direction = Vector3.ZERO
var lerp_speed = 10.0
# offset of the camera from the head 
var head_offset := Vector3(0, 0.1, -0.3)

# if the character was on the floor -> used for jump animation
var was_on_floor = true

var is_attacking := false
var is_dead := false

var health = 24

func start_attack() -> void:
	if is_attacking:
		return
	is_attacking = true
	player_state_machine.travel("Attack")

func attack() -> void:
	for body in hitbox.get_overlapping_bodies():
		if body != self and body.has_method("take_hit"):
			body.take_hit()

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"BasicMannequin/Melee_1H_Attack_Chop":
		is_attacking = false

func update_death_camera(delta: float) -> void:
	bone_global = skeleton_3d.global_transform * skeleton_3d.get_bone_global_pose(bone_head)
	head.position = lerp(head.position, to_local(bone_global.origin) + DEATH_HEAD_OFFSET, lerp_speed * delta)
	head.rotation.x = lerp_angle(head.rotation.x, DEATH_CAMERA_PITCH, 3.0 * delta)

func take_hit(damage := 1) -> void:
	if is_dead:
		return
	health = max(health - damage, 0)
	health_changed.emit(health, FULL_HEARTS)
	if health == 0:
		die()

func die() -> void:
	is_dead = true
	is_attacking = false
	velocity = Vector3.ZERO
	player_animation_tree.active = false
	anim.play("BasicMannequin/Death_A")
	died.emit()
