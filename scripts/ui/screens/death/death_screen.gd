extends CanvasLayer

const MAIN_MENU_SCENE := "res://scenes/ui/screens/main_menu/main_menu.tscn"

@onready var root: Control = $Root
@onready var day_value: Label = $Root/CenterContainer/Panel/VBox/StatsPanel/StatsGrid/DayValue
@onready var monsters_value: Label = $Root/CenterContainer/Panel/VBox/StatsPanel/StatsGrid/MonstersValue
@onready var upgrades_value: Label = $Root/CenterContainer/Panel/VBox/StatsPanel/StatsGrid/UpgradesValue
@onready var coins_spent_value: Label = $Root/CenterContainer/Panel/VBox/StatsPanel/StatsGrid/CoinsSpentValue
@onready var coins_left_value: Label = $Root/CenterContainer/Panel/VBox/StatsPanel/StatsGrid/CoinsLeftValue
@onready var time_value: Label = $Root/CenterContainer/Panel/VBox/StatsPanel/StatsGrid/TimeValue
@onready var retry_button: Button = $Root/CenterContainer/Panel/VBox/Buttons/RetryButton

func _ready() -> void:
	root.visible = false

func show_death(stats: Dictionary) -> void:
	if root.visible:
		return
	day_value.text = str(stats.get("day", 1))
	monsters_value.text = str(stats.get("monsters_defeated", 0))
	upgrades_value.text = str(stats.get("upgrades_bought", 0))
	coins_spent_value.text = str(stats.get("coins_spent", 0))
	coins_left_value.text = str(stats.get("coins_remaining", 0))
	time_value.text = _format_time(float(stats.get("time_survived", 0.0)))
	root.visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	retry_button.grab_focus()

func _format_time(seconds: float) -> String:
	var total := maxi(int(seconds), 0)
	var minutes := total / 60
	var remaining := total % 60
	return "%d:%02d" % [minutes, remaining]

func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _exit_tree() -> void:
	if get_tree() != null and get_tree().paused:
		get_tree().paused = false
