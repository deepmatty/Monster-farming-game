extends Node3D
class_name Plant

const INTERACTION_PROMPT := "On Farming Press [Mouse Left] "

@onready var plant_spot: Marker3D = $Soil_Patch/Plant_Spot

# the same for each plant
var days_since_plant: int
var finished_growing: bool
var current_grow_cycle: int
var total_grow_cycle: int
var total_days_to_grow: int
var days_since_grow: int
var is_planted := false
var my_plant: PlantBase

func _ready() -> void:
	add_to_group("plants")
	# get new day 
	Events.day_night_changed.connect(new_day)

func interact(new_plant: PlantBase) -> Dictionary:
	var price = -1 
	var used_seed = false
	var message = ""
	if is_planted and not finished_growing:
		message = "Plant is not finished growing"
	elif is_planted:
		price = my_plant.sell_price
		message = "Plant was sold for " + str(price) + "Coins"
		harvest()
	elif new_plant == null:
		message = "No seeds available!"
	else:
		used_seed = true
		message = "Planted new " + str(new_plant.plant_name)
		plant(new_plant)
	return {"price": price, "message": message, "used_seed": used_seed}

func get_interaction_prompt():
	if is_planted and finished_growing:
		return INTERACTION_PROMPT + "to harvest"
	elif not is_planted:
		return INTERACTION_PROMPT + "to plant"
	else:
		return "Plant grew " + str(days_since_plant) + "/" + str(total_days_to_grow) + " days"
		

func plant(new_plant: PlantBase):
	finished_growing = false
	my_plant = new_plant
	
	# add everything needed for growing plant
	days_since_plant = 0
	days_since_grow = 0
	current_grow_cycle = 1
	total_grow_cycle = my_plant.plant_scenes.size()
	total_days_to_grow = my_plant.days_pro_cycle * (total_grow_cycle - 1) # since it starts in 1
	
	if my_plant and my_plant.plant_scenes[0]:
		var scaled_plant = my_plant.plant_scenes[0].instantiate()
		scaled_plant.scale = Vector3(0.7, 0.7, 0.7)
		plant_spot.add_child(scaled_plant)
	is_planted = true

func harvest():
	# get money
	is_planted = false
	my_plant = null
	for child in plant_spot.get_children():
		child.queue_free()


# gets called when a new day is started
func new_day(is_night: bool):
	if is_night: 
		return
	if my_plant == null or is_planted == false:
		return

	days_since_plant += 1
	days_since_grow += 1
	if days_since_grow >= my_plant.days_pro_cycle:
		current_grow_cycle += 1
		days_since_grow = 0
		print("growing plant")
		grow()

func grow():
	if finished_growing:
		return 
	for child in plant_spot.get_children():
		child.queue_free()
	if my_plant and my_plant.plant_scenes[current_grow_cycle - 1]:
		var scaled_plant = my_plant.plant_scenes[current_grow_cycle - 1].instantiate()
		scaled_plant.scale = Vector3(0.7, 0.7, 0.7)
		plant_spot.add_child(scaled_plant)
		
		# checking of plant fully grew
		if current_grow_cycle >= total_grow_cycle:
			finished_growing = true
