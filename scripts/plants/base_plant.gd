extends Resource
class_name PlantBase

# different for each plant
@export var plant_name: String
@export var description: String 
@export var plant_scene: PackedScene
@export var grown_scene: PackedScene
@export var icon: Texture2D
@export var days_to_grow: int
@export var sell_price: int 
@export var buy_price: int 
