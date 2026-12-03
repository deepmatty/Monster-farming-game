extends CharacterBody3D

@onready var head: Node3D = $Head
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var skeleton_3d: Skeleton3D = $Rig_Medium/Skeleton3D 
var head_offset := Vector3(0, 0.1, -0.3)
@onready var bone_head: int = skeleton_3d.find_bone("head")

@onready var ray: RayCast3D = $Head/PlayerCamera/InteractCast
@onready var interactText: Label = get_node_or_null("/root/Main/UI/InteractionLabel")

const WALKING_SPEED = 4.0
const RUNNING_SPEED = 6.0
const CROUCH_SPEED = 2.0

const JUMP_VELOCITY = 4.5
const MOUSE_SENS = 0.2
const FULL_HEARTS = 24

var current_speed = 5.0
var target_head_position: Vector3
var bone_global: Transform3D

var direction = Vector3.ZERO
var lerp_speed = 10.0

# if the character was on the floor -> used for jump animation
var was_on_floor = true

# testing out hearts
var health = 24

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x*MOUSE_SENS))
		head.rotate_x(deg_to_rad(-event.relative.y*MOUSE_SENS))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))

func _physics_process(delta: float) -> void:
	
	if ray.is_colliding():
		var target = ray.get_collider()
		if target.has_method("interact"):
			interactText.show()
			if Input.is_action_just_pressed("interact"):
				print("E pressed on: ", target)
				target.interact()
		else:
			interactText.hide()
	else:
		interactText.hide()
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
	
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		anim.play("BasicMannequin/Jump_Idle")
	
	# jump landinh
	if is_on_floor() and not was_on_floor:
		anim.play("BasicMannequin/Jump_Land")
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
	if current_speed == CROUCH_SPEED:
		#TODO: find crouching idle and add. if direction.is_zero_approx():
		anim.play("BasicMannequin/Crouching")
	elif direction.is_zero_approx():
		anim.play("BasicMannequin/Idle_A")
	elif current_speed == RUNNING_SPEED:
		anim.play("BasicMannequin/Running_A")
	elif current_speed == WALKING_SPEED:
		anim.play("BasicMannequin/Walking_A")
	
	move_and_slide()
