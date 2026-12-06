extends Control

const GAME_SCENE := "res://scenes/ui/game_with_hud.tscn"

@onready var play_button: Button = $CenterContainer/MenuPanel/VBox/PlayButton
@onready var options_button: Button = $CenterContainer/MenuPanel/VBox/OptionsButton
@onready var quit_button: Button = $CenterContainer/MenuPanel/VBox/QuitButton

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	play_button.grab_focus()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_options_pressed() -> void:
	var ui_manager = get_node_or_null("/root/UIManager")
	if ui_manager != null:
		ui_manager.open_options()

func _on_quit_pressed() -> void:
	get_tree().quit()
