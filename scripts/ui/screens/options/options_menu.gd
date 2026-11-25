extends CanvasLayer

signal closed

@onready var master_slider: HSlider = $Root/CenterContainer/Panel/VBox/TabContainer/Audio/MasterRow/MasterSlider
@onready var master_value: Label = $Root/CenterContainer/Panel/VBox/TabContainer/Audio/MasterRow/MasterValue
@onready var fullscreen_check: CheckBox = $Root/CenterContainer/Panel/VBox/TabContainer/Video/FullscreenCheck
@onready var vsync_check: CheckBox = $Root/CenterContainer/Panel/VBox/TabContainer/Video/VsyncCheck
@onready var apply_button: Button = $Root/CenterContainer/Panel/VBox/Buttons/ApplyButton
@onready var back_button: Button = $Root/CenterContainer/Panel/VBox/Buttons/BackButton

var _settings = null

func _ready() -> void:
	_settings = get_node_or_null("/root/Settings")
	var volume := 0.8
	var fullscreen := false
	var vsync := true
	if _settings != null:
		volume = _settings.master_volume
		fullscreen = _settings.fullscreen
		vsync = _settings.vsync
	master_slider.value = volume * 100.0
	fullscreen_check.button_pressed = fullscreen
	vsync_check.button_pressed = vsync
	_update_master_label(master_slider.value)

	master_slider.value_changed.connect(_on_master_slider_value_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	vsync_check.toggled.connect(_on_vsync_toggled)
	back_button.grab_focus()

func _on_master_slider_value_changed(value: float) -> void:
	_update_master_label(value)
	if _settings == null:
		return
	_settings.master_volume = value / 100.0
	_settings.apply_audio()

func _on_fullscreen_toggled(toggled_on: bool) -> void:
	if _settings == null:
		return
	_settings.fullscreen = toggled_on
	_settings.apply_video()
	_settings.save_settings()

func _on_vsync_toggled(toggled_on: bool) -> void:
	if _settings == null:
		return
	_settings.vsync = toggled_on
	_settings.apply_video()
	_settings.save_settings()

func _on_apply_pressed() -> void:
	if _settings != null:
		_settings.save_settings()

func _on_back_pressed() -> void:
	if _settings != null:
		_settings.save_settings()
	closed.emit()

func _update_master_label(value: float) -> void:
	master_value.text = "%d%%" % roundi(value)
