extends Node3D
class_name Plant

# TODO: add UI for plants 

@onready var plant_spot: Marker3D = $Soil_Patch/Plant_Spot

# the same for each plant
var days_since_plant: int
var finished_growing: bool
var is_planted := false
var my_plant: PlantBase

func _ready() -> void:
	add_to_group("plants")

func plant_or_harvest(new_plant: PlantBase) -> Dictionary:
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
	
func new_day():
	if my_plant == null or is_planted == false:
		return
	days_since_plant += 1
	if days_since_plant >= my_plant.days_to_grow:
		print("growing plant")
		grow()

func plant(new_plant: PlantBase):
	days_since_plant = 0
	finished_growing = false
	my_plant = new_plant
	if my_plant and my_plant.plant_scene:
		var scaled_plant = my_plant.plant_scene.instantiate()
		scaled_plant.scale = Vector3(0.7, 0.7, 0.7)
		plant_spot.add_child(scaled_plant)
	is_planted = true

func harvest():
	# get money
	is_planted = false
	my_plant = null
	for child in plant_spot.get_children():
		child.queue_free()

func grow():
	if finished_growing:
		return 
	for child in plant_spot.get_children():
		child.queue_free()
	if my_plant and my_plant.grown_scene:
		var scaled_plant = my_plant.grown_scene.instantiate()
		scaled_plant.scale = Vector3(0.7, 0.7, 0.7)
		plant_spot.add_child(scaled_plant)
		finished_growing = true
		
