extends CharacterBody3D

@export var speed := 3.0
@export var anim_speed := 1.0
@export var anim_path: NodePath = ^"Skeleton_Warrior/AnimationPlayer"
@onready var agent: NavigationAgent3D = $NavigationAgent3D
var player: Node3D
var is_hit: bool = false

enum State {
	ChaseState,
	AttackState
}

@onready var anim: AnimationPlayer = get_node(anim_path)

var state: State = State.ChaseState

func _ready() -> void:
	anim.speed_scale = anim_speed
	await get_tree().physics_frame
	player = get_tree().get_first_node_in_group("player")

func _physics_process(_delta: float) -> void:
		
	if player == null:
		return
	agent.target_position = player.global_position
	if agent.is_navigation_finished():
		velocity.x = 0
		velocity.z = 0
		set_state(State.AttackState)
	else:
		set_state(State.ChaseState)
		var dir := agent.get_next_path_position() - global_position
		dir.y = 0
		if dir.length() > 0.01:
			velocity.x = dir.normalized().x * speed
			velocity.z = dir.normalized().z * speed
			look_at(global_position + dir, Vector3.UP)
	if not is_on_floor():
		velocity.y -= 9.8 * _delta
	move_and_slide()
	
func set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	match state:
		State.ChaseState:
			anim.play("warrior/Running_B")
		State.AttackState:
			anim.play("warrior/Melee_1H_Attack_Chop")
	
func take_hit():
	is_hit = true
	anim.play("warrior/Hit_B")
	await anim.animation_finished
	is_hit = false
