extends Control

@export var caption: String = "Coins"
@export var icon_texture: Texture2D

@onready var icon: TextureRect = $Icon
@onready var value_label: Label = $ValueLabel

func _ready() -> void:
	if icon_texture:
		icon.texture = icon_texture
	set_value(0)

func set_value(value: int) -> void:
	value_label.text = "%s: %d" % [caption, value]
