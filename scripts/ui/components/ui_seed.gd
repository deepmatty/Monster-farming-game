extends PanelContainer
class_name SeedSlot

@onready var icon_ui: TextureRect = $HBoxContainer/Icon
@onready var count_label: Label = $HBoxContainer/Count
@onready var name_label: Label = $HBoxContainer/Name


func setup(name: String, icon: Texture2D, count: int) -> void:
	icon_ui.texture = icon
	count_label.text = "%dx" % count
	name_label.text = name

func set_count(count: int) -> void:
	count_label.text = "%dx" % count

func set_selected(selected: bool) -> void:
	theme_type_variation = &"SlotPanelSelected" if selected else &"SlotPanel"
