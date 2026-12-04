extends Node

const OPTIONS_SCENE := preload("res://scenes/ui/screens/options/options_menu.tscn")

var _options: Node = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _options != null:
		close_options()
	else:
		open_options()
	get_viewport().set_input_as_handled()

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
	get_tree().paused = false
	var current := get_tree().current_scene
	if current != null and current.scene_file_path == "res://scenes/base_level.tscn":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
