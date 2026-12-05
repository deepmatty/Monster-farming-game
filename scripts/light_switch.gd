extends Node3D

@export var day_night: Node
@export var plants: Array[Plant] 

func interact()-> void:
	if day_night and day_night.has_method("toggle_day_night"):
		# every plant possible in the world 
		for plant in plants:
			plant.new_day()
		day_night.toggle_day_night()
	else:
		print("error: check if day_night node is connected to DayNightController")
