extends CharacterBody3D
 
const MOUSE_SENS = 0.2
const FULL_HEATH := 300
const ITEM_EQUIP = preload("uid://cul4rt40dfxxa")

# everything to do with UI

var current_health: int = FULL_HEATH


@onready var head: Node3D = $Head
@onready var skeleton_3d: Skeleton3D = $Rig_Medium/Skeleton3D
@onready var bone_head: int = skeleton_3d.find_bone("head")
@onready var player_animation_tree: AnimationTree = $PlayerStateMachine
@onready var player_base_anim: AnimationNodeStateMachinePlayback = player_animation_tree.get("parameters/Movement/playback")
@onready var player_hitbox: Area3D = $MeleeHitbox
@onready var ranged_hitbox: Area3D = $RangedHitbox
@onready var weapon: BoneAttachment3D = $Rig_Medium/Skeleton3D/Weapon
@onready var ray: RayCast3D = $Head/PlayerCamera/InteractCast
@onready var interactText: Label = get_node_or_null("/root/Main/UI/InteractionLabel")
@onready var audio_design: AudioManager = $AudioDesign


# States
@export var states: Array[PlayerState] = []
var state_name_dict: Dictionary[String,PlayerState] = {}
var active_state: PlayerState = null

# Weapon
@export var weapons: Array[BaseWeapon] = [null, null, null, null]
var current_weapon: BaseWeapon 

# Plants
@export var seeds: Array[PlantBase] = []

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x*MOUSE_SENS))
		head.rotate_x(deg_to_rad(-event.relative.y*MOUSE_SENS))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))
	if active_state.has_method("input"):
		active_state.input(event)
	if event.is_action_pressed("equip"):
		var index = -1
		match event.physical_keycode:
			KEY_1: index = 0 # fist
			KEY_2: index = 1 # sword
			KEY_3: index = 2 # wand
			KEY_4: index = 3 # farming
		if index != -1:
			equip(index)

func _ready() -> void:
	# set ui for health 
	Events.health_changed.emit.call_deferred(current_health, FULL_HEATH)
	# set ui for weapons
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	current_weapon = weapons[0]
	for state in states:
		state.character = self
		state.head = head
		state.skeleton_3d = skeleton_3d
		state.bone_head = bone_head
		state.current_health = current_health
		state.player_animation_tree = player_animation_tree
		state.player_base_anim = player_base_anim
		state.player_hitbox = player_hitbox
		state.ranged_hitbox = ranged_hitbox
		state.seeds = seeds
		state.audio_manager = audio_design
		state_name_dict[state.name] = state
		state.equip(current_weapon)
	active_state = states[0]
	active_state.enter()

func switch_state(state_name: String):
	active_state = state_name_dict[state_name]

func _physics_process(delta: float) -> void:
	
	# TODO: maybe needs to be changed to state machine -> a bit awkward here
	if ray.is_colliding():
		var target = ray.get_collider().get_parent()
		if target.has_method("interact"):
			interactText.show()
			if Input.is_action_just_pressed("interact_with_e"):
				print("E pressed on: ", target)
				target.interact()
		else:
			interactText.hide()
	else:
		interactText.hide()
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	if active_state.has_method("process"):
		active_state.process(delta)

	move_and_slide()

# MERGE-NOTE(wavesystem): bkranz2-uni - hurt state no longer used, short invincibility after a hit instead
const HIT_INVINCIBLE_MS := 400
var _invincible_until := 0

# invincible right after a hit or while dying
func take_hit(damage:= 1):
	if Time.get_ticks_msec() < _invincible_until || active_state.name == "dying" || active_state.name == "dead":
		print("did not enter take_hit")
		return
	_invincible_until = Time.get_ticks_msec() + HIT_INVINCIBLE_MS
	print("take hit")
	current_health = max(current_health - damage, 0)
	Events.health_changed.emit(current_health, FULL_HEATH)
	for state in states:
		state.current_health = current_health
	active_state.take_hit(damage)

# equip current weapon
func equip(i: int):
	if current_weapon == weapons[i]:#
		return
	current_weapon = weapons[i]
	for child in weapon.get_children():
		child.queue_free()
	if current_weapon and current_weapon.scene:
		weapon.add_child(current_weapon.scene.instantiate())
	for state in states:
		state.equip(current_weapon)
	audio_design.play_sfx_at_player(ITEM_EQUIP)
	
