extends Node

const OPTIONS_SCENE := preload("res://scenes/ui/screens/options/options_menu.tscn")
const MAIN_MENU_SCENE := "res://scenes/ui/screens/main_menu/main_menu.tscn"
const CREDITS_SCENE := preload("res://scenes/ui/screens/credits/credits.tscn")


var _options: Node = null
var _credits: Node = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	var current := get_tree().current_scene
	if _options == null and current != null and current.scene_file_path == MAIN_MENU_SCENE:
		get_viewport().set_input_as_handled()
		return
	if _options != null:
		close_options()
	else:
		open_options()
	get_viewport().set_input_as_handled()

func open_credits() -> void:
	if _credits != null:
		return
	_credits = CREDITS_SCENE.instantiate()
	_credits.connect("closed", close_credits)
	get_tree().root.add_child(_credits)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func close_credits() -> void:
	if _credits == null:
		return
	_credits.queue_free()
	_credits = null
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func open_options() -> void:
	if _options != null:
		return
	_options = OPTIONS_SCENE.instantiate()
	_options.connect("closed", close_options)
	get_tree().root.add_child(_options)
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func close_options() -> void:
	if _options == null:
		return
	var settings = get_node_or_null("/root/Settings")
	if settings != null:
		settings.save_settings()
	_options.queue_free()
	_options = null
	var current := get_tree().current_scene
	if current != null and current.scene_file_path == "res://scenes/base_level.tscn":
		get_tree().paused = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif current != null and current.scene_file_path == "res://scenes/ui/screens/main_menu/main_menu.tscn":
		get_tree().paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		get_tree().paused = false
