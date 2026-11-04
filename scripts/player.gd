extends CharacterBody3D

var current_speed = 5.0

const WALKING_SPEED = 4.0
const RUNNING_SPEED = 6.0
const CROUCH_SPEED = 2.0
const CROUCH_DEPTH = 0.6

const JUMP_VELOCITY = 4.5
const MOUSE_SENS = 0.2

const FULL_HEARTS = 24

var direction = Vector3.ZERO
var lerp_speed = 10.0
@onready var head: Node3D = $Head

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
	
		# change speed to croach, crouch is dominent
	if Input.is_action_pressed("crouch"):
		current_speed = CROUCH_SPEED
		head.position.y = lerp(head.position.y, 1.8 - CROUCH_DEPTH, delta*lerp_speed)
	else:
		head.position.y = lerp(head.position.y, 1.8, delta*lerp_speed)
		# change speed to sprint
		if Input.is_action_pressed("sprint"):
			current_speed = RUNNING_SPEED
		else:
			current_speed = WALKING_SPEED

	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction, (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized(), delta * lerp_speed)
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()
