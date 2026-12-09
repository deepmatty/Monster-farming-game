extends Resource
class_name BaseWeapon

enum WeaponType{
	MELEE, RANGED, FARMING
}

@export var name: String
@export var description: String 
@export var type: WeaponType
@export var scene: PackedScene
@export var damage := 1
@export var attack_animation: StringName
@export var sound: AudioStream
@export var cost: int = 20
@export var icon: Texture2D
