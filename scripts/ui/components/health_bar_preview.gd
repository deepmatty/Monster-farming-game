extends Control

const MAX_HEALTH := 24.0

@onready var health_bar = $CenterContainer/VBox/HealthBar
@onready var damage_button: Button = $CenterContainer/VBox/Buttons/DamageButton
@onready var heal_button: Button = $CenterContainer/VBox/Buttons/HealButton
@onready var reset_button: Button = $CenterContainer/VBox/Buttons/ResetButton

var _health := MAX_HEALTH

func _ready() -> void:
	damage_button.pressed.connect(_on_damage_pressed)
	heal_button.pressed.connect(_on_heal_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	_apply(false)

func _on_damage_pressed() -> void:
	_health = maxf(_health - 2.0, 0.0)
	_apply(true)

func _on_heal_pressed() -> void:
	_health = minf(_health + 2.0, MAX_HEALTH)
	_apply(true)

func _on_reset_pressed() -> void:
	_health = MAX_HEALTH
	_apply(true)

func _apply(animate: bool) -> void:
	health_bar.set_health(_health, MAX_HEALTH, animate)
