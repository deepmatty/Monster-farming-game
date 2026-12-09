extends Control

@export var game_world: Node
@export var menu_layer: CanvasLayer
@export var pause_world_on_menu: bool = true
@export var menu_camera: Camera3D # or Camera2D for 2D games
@export var gameplay_camera: Camera3D # or Camera2D for 2D games
 
const GAME_SCENE := "res://scenes/ui/game_with_hud.tscn"

func _ready() -> void:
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
	var play_button := get_node_or_null("CanvasLayer/MainMenu/MenuPanel/VBox/PlayButton") as Button
	if play_button:
		play_button.grab_focus()

func _on_play_pressed() -> void:
	if gameplay_camera:
		gameplay_camera.make_current()
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_play_from_embedded_world_pressed() -> void:
	get_tree().paused = false
	_set_gameplay_active(true)
	if menu_layer:
		menu_layer.visible = false
	if game_world:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_options_pressed() -> void:
	var ui_manager = get_node_or_null("/root/UIManager")
	if ui_manager:
		ui_manager.open_options()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _set_gameplay_active(active: bool) -> void:
	if not game_world:
		return
	# Optional: disable player input or gameplay nodes if you don't want full tree pause
	var player := game_world.find_child("Player", true, false)
	if player:
		player.set_process_input(active)
		player.set_process_unhandled_input(active)
		player.set_physics_process(active)
