extends Control

@onready var sign = $CenterContainer/VBox/DayNightSign
@onready var toggle_button: Button = $CenterContainer/VBox/ToggleButton

var _is_day := true
var _day := 1

func _ready() -> void:
	toggle_button.pressed.connect(_on_toggle_pressed)
	_apply_state(false)

func _on_toggle_pressed() -> void:
	if _is_day:
		_is_day = false
	else:
		_is_day = true
		_day += 1
	_apply_state(true)

func _apply_state(animate: bool = true) -> void:
	sign.set_day(_day)
	sign.set_day_night(_is_day, animate)
	toggle_button.text = "Switch to Night" if _is_day else "Switch to Day"
