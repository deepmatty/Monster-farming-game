extends CanvasLayer

signal resumed

const OPTIONS_SCENE := preload("res://scenes/ui/screens/options/options_menu.tscn")
const MAIN_MENU_SCENE := "res://scenes/ui/screens/main_menu/main_menu.tscn"
const OPTIONS_LAYER := 30

@export var capture_mouse_on_resume := true

@onready var root: Control = $Root
@onready var resume_button: Button = $Root/CenterContainer/Panel/VBox/ResumeButton

var _options: CanvasLayer = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if event is InputEventKey and event.echo:
		return
	var current := get_tree().current_scene
	if current != null and current.scene_file_path == MAIN_MENU_SCENE:
		return
	if _options != null:
		_on_options_closed()
	elif root.visible:
		resume()
	else:
		open()
	get_viewport().set_input_as_handled()

func open() -> void:
	if root.visible or _options != null:
		return
	root.visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	resume_button.grab_focus()

func resume() -> void:
	if not root.visible or _options != null:
		return
	root.visible = false
	get_tree().paused = false
	if capture_mouse_on_resume:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	resumed.emit()

func _on_resume_pressed() -> void:
	resume()

func _on_options_pressed() -> void:
	if _options != null:
		return
	_options = OPTIONS_SCENE.instantiate() as CanvasLayer
	_options.layer = OPTIONS_LAYER
	_options.connect("closed", _on_options_closed)
	get_tree().root.add_child(_options)
	root.visible = false

func _on_options_closed() -> void:
	if _options == null:
		return
	_options.queue_free()
	_options = null
	if is_inside_tree():
		root.visible = true
		resume_button.grab_focus()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().quit()

func _exit_tree() -> void:
	if get_tree() != null and get_tree().paused:
		get_tree().paused = false
	if _options != null and is_instance_valid(_options):
		_options.queue_free()
		_options = null
