extends PanelContainer
class_name ShopCard

signal buy_pressed

const COIN_ICON := preload("res://assets/UI/icons/GoldCoinIcon_cozy.png")

var icon_rect: TextureRect
var name_label: Label
var level_label: Label
var description: Label
var cost_label: Label
var button: Button

# _init runs on ShopCard.new(), so all nodes exist right away
func _init() -> void:
	custom_minimum_size = Vector2(350, 190)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	theme_type_variation = &"CardPanel"

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	content.add_child(header)

	icon_rect = _make_icon(40)
	header.add_child(icon_rect)

	name_label = _make_label(22)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(name_label)

	level_label = _make_label(14)
	level_label.add_theme_color_override("font_color", Color(0.55, 0.8, 1.0))
	header.add_child(level_label)

	description = _make_label(14)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
	description.custom_minimum_size = Vector2(0, 42)
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(description)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	footer.alignment = BoxContainer.ALIGNMENT_END
	content.add_child(footer)

	var coin := _make_icon(22)
	coin.texture = COIN_ICON
	footer.add_child(coin)

	cost_label = _make_label(18)
	cost_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	footer.add_child(cost_label)

	button = Button.new()
	button.custom_minimum_size = Vector2(112, 44)
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(func(): buy_pressed.emit())
	footer.add_child(button)

func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func _make_icon(icon_size: int) -> TextureRect:
	var rect := TextureRect.new()
	rect.custom_minimum_size = Vector2(icon_size, icon_size)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return rect
