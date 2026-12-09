extends Resource
class_name PlantBase

# different for each plant
@export var plant_name: String
@export var description: String 
@export var plant_scenes: Array[PackedScene]
@export var icon: Texture2D
@export var days_pro_cycle := 1
@export var sell_price := 20
@export var buy_price := 10
