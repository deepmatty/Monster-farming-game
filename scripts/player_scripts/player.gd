extends CharacterBody3D

const ITEM_EQUIP = preload("uid://cul4rt40dfxxa")
const MOUSE_SENS = 0.2

@export var day_night_controller: Node


@export var full_health := 100
@export var starting_coins := 20

var current_coins: int
var current_health: int

@onready var head: Node3D = $Head
@onready var skeleton_3d: Skeleton3D = $Rig_Medium/Skeleton3D
@onready var bone_head: int = skeleton_3d.find_bone("head")
@onready var player_animation_tree: AnimationTree = $PlayerStateMachine
@onready var player_base_anim: AnimationNodeStateMachinePlayback = player_animation_tree.get("parameters/Movement/playback")
@onready var player_hitbox: Area3D = $MeleeHitbox
@onready var ranged_hitbox: Area3D = $RangedHitbox
@onready var weapon: BoneAttachment3D = $Rig_Medium/Skeleton3D/Weapon
@onready var audio_design: AudioManager = $AudioDesign
@onready var interact_ray: InteractRay = $Head/PlayerCamera/InteractRay

# used for take_hit
const HIT_INVINCIBLE_MS := 400
var _invincible_until := 0

# States
@export var states: Array[PlayerState] = []
var state_name_dict: Dictionary[String,PlayerState] = {}
var active_state: PlayerState = null

# Weapon
@export var weapons: Array[BaseWeapon] = [null, null, null, null]
var current_weapon: BaseWeapon 

# Plants
var plant_order: Array[PlantBase] = []
var current_index: int = -1 
@export var seeds: Dictionary[PlantBase, int]
var current_seed: PlantBase:  
	get:
		return plant_order[current_index] if current_index >= 0 else null



func _input(event: InputEvent) -> void:
	# Fix Mouse Input to the Screen
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x*MOUSE_SENS))
		head.rotate_x(deg_to_rad(-event.relative.y*MOUSE_SENS))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))
	
	# Use Code from state if that state has the method "input"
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
	if event.is_action_pressed("next_seed"):
		cycle_seed()

func is_daytime() -> bool:
	if day_night_controller == null:
		return false
	return day_night_controller.is_daytime

func _set_ui():
	Events.health_changed.emit(current_health, full_health)
	for i in range(weapons.size()):
		Events.bought_new_weapon.emit(weapons[i], i)
	Events.equip_new_weapon.emit(0)
	Events.coins_changed.emit(current_coins)
	for seed in plant_order:
		Events.changed_current_seed.emit(seed.plant_name, seed.icon, seeds[seed])
	if current_seed != null:
		Events.change_selected_seed.emit(current_seed.plant_name)


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	current_weapon = weapons[0]
	# go through each state and give each state variables 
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
		state.interact_ray = interact_ray
		#state.seeds = seeds
		state.audio_manager = audio_design
		state_name_dict[state.name] = state
		state.equip(current_weapon)
	active_state = states[0]
	active_state.enter()
	
	# set base values
	current_coins = starting_coins
	current_health = full_health
	
	# get new day 
	Events.day_night_changed.connect(full_heal)
	
	# seed related code 
	plant_order.assign(seeds.keys())
	if not plant_order.is_empty():
		current_index = 0
	
	# set ui for player related things
	call_deferred("_set_ui")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if active_state.has_method("process"):
		active_state.process(delta)
	move_and_slide()


# invincible right after a hit or while dying
# hurt state no longer used, short invincibility after a hit instead
func take_hit(damage:= 1):
	if Time.get_ticks_msec() < _invincible_until || active_state.name == "dying" || active_state.name == "dead":
		print("did not enter take_hit")
		return
	_invincible_until = Time.get_ticks_msec() + HIT_INVINCIBLE_MS
	print("take hit")
	current_health = max(current_health - damage, 0)
	Events.health_changed.emit(current_health, full_health)
	for state in states:
		state.current_health = current_health
	active_state.take_hit(damage)

func switch_state(state_name: String):
	active_state = state_name_dict[state_name]

func spend_coins(price: int) -> bool:
	if current_coins < price:
		return false
	current_coins -= price
	Events.coins_changed.emit(current_coins)
	return true

# get coins mostly from harvisting
func add_coins(amount: int):
	print("got "+ str(amount) + " of coins")
	current_coins += amount
	Events.coins_changed.emit(current_coins)

## shop related upgrades

# player upgrades 
func add_player_update(upgrade: PlayerUpgrade):
	if upgrade.type == "health":
		current_health += upgrade.add_health
		full_health += upgrade.add_health
		Events.health_changed.emit(current_health, full_health)
	# here can be potential future upgrades added

# update weapon type
func upgrade_weapon(new_weapon: BaseWeapon):
	var index_changed: int = -1
	if new_weapon.type == BaseWeapon.WeaponType.MELEE:
		weapons[1] = new_weapon
		index_changed = 1
	elif new_weapon.type == BaseWeapon.WeaponType.RANGED:
		weapons[2] = new_weapon
		index_changed = 2
	elif new_weapon.type == BaseWeapon.WeaponType.FARMING:
		weapons[3] = new_weapon
		index_changed = 3
	# Signal events for HUD
	Events.bought_new_weapon.emit(new_weapon, index_changed)

# TODO: is this used anywhere?
func _is_daytime() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return true
	var controller := scene.find_child("DayNightController", true, false)
	if controller == null:
		return true
	var value = controller.get("is_daytime")
	return true if value == null else bool(value)

# adds seed to the seeds -> used in store
func add_seed(seed: PlantBase) -> void:
	if not seeds.has(seed):
		plant_order.append(seed)        
		seeds[seed] = 0
	seeds[seed] += 1

	if current_index == -1:           
		current_index = 0
		Events.change_selected_seed.emit(seed.plant_name)

	Events.changed_current_seed.emit(seed.plant_name, seed.icon, seeds[seed])

# removes seed from seeds 
func used_seed() -> bool:
	var used := current_seed
	if used == null or not seeds.has(used):
		return false

	seeds[used] -= 1
	var left: int = seeds[used]

	if left <= 0:
		seeds.erase(used)
		plant_order.erase(used)
		# next seed slides into this index; clamps to the last one,
		# and becomes -1 (null) only when nothing is left
		current_index = mini(current_index, plant_order.size() - 1)

	Events.changed_current_seed.emit(used.plant_name, used.icon, left)   # UI updates/frees the slot first
	if left <= 0 and current_seed != null:
		Events.change_selected_seed.emit(current_seed.plant_name)       # then highlight the new one
	return true
	
func full_heal(is_night: bool):
	if is_night:
		return
	current_health = full_health
	Events.health_changed.emit(current_health, full_health)


## changing currently euipped seed or weapon
# equip current seed
func cycle_seed() -> void:
	if plant_order.is_empty():
		return
	current_index = posmod(current_index + 1, plant_order.size())
	# call to ui that current seed is changed
	Events.change_selected_seed.emit(current_seed.plant_name)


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
	# Audio
	audio_design.play_sfx_at_player(ITEM_EQUIP)
	# Signal to HUD, to update hud
	Events.equip_new_weapon.emit(i)
