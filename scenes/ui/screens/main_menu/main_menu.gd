extends Control

@export var game_world: Node
@export var menu_layer: CanvasLayer
@export var pause_world_on_menu: bool = true
@export var menu_camera: Camera3D # or Camera2D for 2D games
@export var gameplay_camera: Camera3D # or Camera2D for 2D games
@export var player_body: CharacterBody3D
 
const GAME_SCENE := "res://scenes/ui/game_with_hud.tscn"
const CREDITS_SCENE := preload("res://scenes/ui/screens/credits/credits.tscn")


func _ready() -> void:
	if player_body:
		player_body.visible = false
	if menu_camera:
		menu_camera.make_current()
	if not game_world:
		game_world = get_node_or_null("Main")
	if not menu_layer:
		menu_layer = get_node_or_null("CanvasLayer")
	if menu_layer:
		menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	if pause_world_on_menu:
		get_tree().paused = true
	_set_gameplay_active(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var play_button := get_node_or_null("CanvasLayer/MenuPanel/MenuPanelContainer/VBox/PlayButton") as Button
	if play_button:
		play_button.grab_focus()

func _on_play_pressed() -> void:
	if gameplay_camera:
		gameplay_camera.make_current()
	if player_body:
		player_body.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_play_from_embedded_world_pressed() -> void:
	get_tree().paused = false
	_set_gameplay_active(true)
	if menu_layer:
		menu_layer.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_options_pressed() -> void:
	var ui_manager = get_node_or_null("/root/UIManager")
	if ui_manager:
		ui_manager.open_options()

func _on_credits_pressed() -> void:
	var ui_manager = get_node_or_null("/root/UIManager")
	if ui_manager:
		ui_manager.open_credits()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _set_gameplay_active(active: bool) -> void:
	if not game_world:
		return
