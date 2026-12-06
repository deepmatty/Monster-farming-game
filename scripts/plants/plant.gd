extends Node3D
class_name Plant

# TODO: add UI for plants 

@onready var plant_spot: Marker3D = $Soil_Patch/Plant_Spot

# result if we planted ot harvested
enum Result { NOTHING, PLANTED, HARVESTED }

# the same for each plant
var days_since_plant: int
var finished_growing: bool
var is_planted := false
var my_plant: PlantBase

func plant_or_harvest(new_plant: PlantBase) -> Result:
	if is_planted and not finished_growing:
		return Result.NOTHING
	if is_planted:
		harvest()
		return Result.HARVESTED
	if new_plant == null:
		return Result.NOTHING
	plant(new_plant)
	return Result.PLANTED
	
func new_day():
	if my_plant == null or is_planted == false:
		return
	days_since_plant += 1
	if days_since_plant >= my_plant.days_to_grow:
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
	# TODO: get money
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
		
