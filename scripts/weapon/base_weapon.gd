extends Resource
class_name BaseWeapon

enum weapon_type{
	MELEE, RANGED, FARMING
}

@export var name: String
@export var type: weapon_type
@export var scene: PackedScene
@export var damage := 1
@export var attack_animation: StringName
