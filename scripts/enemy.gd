extends CharacterBody3D

# TODO: changed so that enemies stop attacking once player is dying or dead
# TODO: add hitback if hit 

signal health_changed(current: int, maximum: int)
signal died


@export var speed := 3.0
@export var anim_speed := 1.0
@export var damage := 1
@export var max_health := 3
@export var acceleration := 15.0
@export var turn_speed := 8.0
@export var reaction_time := 0.2
@export var anim_path: NodePath = ^"Skeleton_Warrior/AnimationPlayer"


@onready var ranged_particles: Node3D = $RangedParticles
@onready var agent: NavigationAgent3D = $NavigationAgent3D
@onready var hitbox: Area3D = $Hitbox
@onready var health := max_health
@onready var audio_design_enemy: AudioManagerEnemy = $AudioDesignEnemy


var player: Node3D
var is_hit: bool = false
var is_dead: bool = false
var retarget_timer := 0.0

const HIT_TIME = 0.4

# knock back when hit by ranged attack
var knock_back = Vector3.ZERO
var knock_time = 50.0
var knock_strength := 4.0

enum State {
	ChaseState,
	AttackState
}

@onready var anim: AnimationPlayer = get_node(anim_path)

var state: State = State.ChaseState

func _ready() -> void:
	anim.speed_scale = anim_speed
	anim.animation_finished.connect(_on_animation_finished)
	await get_tree().physics_frame
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if player == null:
		return
	
	knock_back = knock_back.move_toward(Vector3.ZERO, knock_time * delta)
	
	
	retarget_timer -= delta
	if retarget_timer <= 0.0:
		agent.target_position = player.global_position
		retarget_timer = reaction_time
	if agent.is_navigation_finished():
		velocity.x = 0
		velocity.z = 0
		set_state(State.AttackState)
		var to_player := player.global_position - global_position
		rotation.y = lerp_angle(rotation.y, atan2(-to_player.x, -to_player.z), turn_speed * delta)
	else:
		set_state(State.ChaseState)
		var dir := agent.get_next_path_position() - global_position
		dir.y = 0
		if dir.length() > 0.01:
			var target_velocity := dir.normalized() * speed
			var horizontal := Vector2(velocity.x, velocity.z).move_toward(Vector2(target_velocity.x, target_velocity.z), acceleration * delta)
			velocity.x = horizontal.x + knock_back[0]
			# MERGE-NOTE(wavesystem): bkranz2-uni - knock_back[1] was the y axis, should be z
			velocity.z = horizontal.y + knock_back.z
			rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), turn_speed * delta)
	# MERGE-NOTE(wavesystem): bkranz2-uni - added: use knockback velocity while staggered
	if is_hit:
		velocity.x = knock_back.x
		velocity.z = knock_back.z
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
	
func set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	play_state_animation()

func play_state_animation() -> void:
	# MERGE-NOTE(wavesystem): bkranz2-uni - added: keep the hit animation from being overwritten
	if is_hit:
		return
	match state:
		State.ChaseState:
			anim.play("warrior/Running_B")
		State.AttackState:
			audio_design_enemy.play_fight()
			anim.play("warrior/Melee_1H_Attack_Chop")
			_swing()

func _swing() -> void:
	await get_tree().create_timer(HIT_TIME / anim.speed_scale).timeout
	if state == State.AttackState and not is_dead and not is_hit:
		attack()

func _on_animation_finished(anim_name: StringName) -> void:
	if is_dead:
		if anim_name == &"warrior/Death_A":
			queue_free()
		return
	play_state_animation()

func attack() -> void:
	print("attack")
	if is_dead:
		return
	for body in hitbox.get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_hit"):
			body.take_hit(damage)
			
func take_ranged_hit(player_place: Vector3, amount := 1): # TODO: sparkles launched from here
	if is_dead:
		return
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)
	
	# launch attack particles
	if ranged_particles != null:
		ranged_particles.launch(player_place, global_position)
	
	if health == 0:
		die()
		return
	is_hit = true
	anim.play("warrior/Hit_B")
	
	var dir := (global_position - player_place).normalized()
	knock_back = dir * knock_strength
	
	await anim.animation_finished
	# MERGE-NOTE(wavesystem): bkranz2-uni - added: resume move/attack animation after hit
	is_hit = false
	if not is_dead:
		play_state_animation()
			
func take_hit(amount := 1) -> void:
	if is_dead:
		return
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)
	if health == 0:
		die()
		return
	is_hit = true
	anim.play("warrior/Hit_B")
	await anim.animation_finished
	is_hit = false
	# MERGE-NOTE(wavesystem): bkranz2-uni - added: resume move/attack animation after hit
	if not is_dead:
		play_state_animation()

func die() -> void:
	is_dead = true
	velocity = Vector3.ZERO
	$CollisionShape3D.set_deferred("disabled", true)
	hitbox.set_deferred("monitoring", false)
	anim.play("warrior/Death_A")
	died.emit()
