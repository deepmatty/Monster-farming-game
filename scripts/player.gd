extends CharacterBody3D

signal health_changed(current: int, maximum: int)
signal died

@onready var head: Node3D = $Head
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var skeleton_3d: Skeleton3D = $Rig_Medium/Skeleton3D 
@onready var bone_head: int = skeleton_3d.find_bone("head")
@onready var player_animation_tree: AnimationTree = $PlayerStateMachine
@onready var player_state_machine: AnimationNodeStateMachinePlayback = player_animation_tree.get("parameters/BasicMovement/playback")
@onready var hitbox: Area3D = $Hitbox

const WALKING_SPEED = 4.0
const RUNNING_SPEED = 6.0
const CROUCH_SPEED = 2.0

const JUMP_VELOCITY = 4.5
const MOUSE_SENS = 0.2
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

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	player_animation_tree.animation_finished.connect(_on_animation_finished)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not is_dead:
		rotate_y(deg_to_rad(-event.relative.x*MOUSE_SENS))
		head.rotate_x(deg_to_rad(-event.relative.y*MOUSE_SENS))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))

func _physics_process(delta: float) -> void:
	if is_dead:
		update_death_camera(delta)
		return
	
		# change speed to croach, crouch is dominent
	if Input.is_action_pressed("crouch"):
		current_speed = CROUCH_SPEED
		head_offset = Vector3(0, 0.1, -0.5)
	else:
		head_offset = Vector3(0, 0.1, -0.15)
		# change speed to sprint
		if Input.is_action_pressed("sprint"):
			current_speed = RUNNING_SPEED
		else:
			current_speed = WALKING_SPEED
	
		# changing height of camera/head depending on the bone
		bone_global = skeleton_3d.global_transform * skeleton_3d.get_bone_global_pose(bone_head)
		target_head_position = to_local(bone_global.origin) + head_offset
		head.position = lerp(head.position, target_head_position, lerp_speed * delta)
	
	if Input.is_action_just_pressed("attack"): 
		start_attack()
		
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		player_state_machine.travel("Jump_Start")
	
	# jump landinh
	if is_on_floor() and not was_on_floor:
		player_state_machine.travel("Jump_Land")
		was_on_floor = true

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		was_on_floor = false
		anim.play("BasicMannequin/Jump_Start")

	#
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)
	if direction:
		# set animation
		
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
	if is_attacking:
		pass
	elif current_speed == CROUCH_SPEED:
		#TODO: find crouching idle and add. if direction.is_zero_approx():
		player_state_machine.travel("Crouching")
	elif direction.is_zero_approx():
		player_state_machine.travel("Idle")
	elif current_speed == RUNNING_SPEED:
		player_state_machine.travel("Running")
	elif current_speed == WALKING_SPEED:
		player_state_machine.travel("Walking")
	
	move_and_slide()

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

		
