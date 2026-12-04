extends StaticBody3D

@export var day_night: Node

func interact()-> void:
	if day_night and day_night.has_method("toggle_day_night"):
		day_night.toggle_day_night()
	else:
		print("error: check if day_night node is connected to DayNightController")
	
