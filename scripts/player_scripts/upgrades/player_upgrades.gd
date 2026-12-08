extends Resource
class_name PlayerUpgrade

enum UpgrapeType {
	HEALTH,
	SPEED
}

@export var add_health: int 
@export var name: String
@export var type: String
@export var cost := 20
@export var icon: Texture2D
@export var description: String 
