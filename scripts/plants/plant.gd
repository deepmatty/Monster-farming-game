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

func plant_or_harvest(new_plant: PlantBase) -> int:
	var price = -1 
	if is_planted and not finished_growing:
		price = -1
	elif is_planted:
		price = my_plant.sell_price
		harvest()
	elif new_plant == null:
		return -2
	else:
		price = -3
		plant(new_plant)
	return price
	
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
		print("Tried planting a plant")
		plant_spot.add_child(my_plant.plant_scene.instantiate())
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
		print("Plant grew")
		plant_spot.add_child(my_plant.grown_scene.instantiate())
		finished_growing = true
		
