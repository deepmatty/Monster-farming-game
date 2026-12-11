extends Control

@export_file("*.csv") var credits_csv_path: String = "res://data/credits.csv"
@export var list_container: Container # VBoxContainer (single column) or GridContainer (columns = 4)
@export var skip_header_row: bool = true

func _ready() -> void:
	_populate_credits()

func _populate_credits() -> void:
	if not list_container or not FileAccess.file_exists(credits_csv_path):
		push_warning("Credits CSV or list_container not found.")
		return

	var file := FileAccess.open(credits_csv_path, FileAccess.READ)
	var is_first_row := true

	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 0 or (row.size() == 1 and row[0].strip_edges() == ""):
			continue

		if is_first_row and skip_header_row:
			is_first_row = false
			continue
		is_first_row = false

		var used_for := row[0].strip_edges() if row.size() > 0 else ""
		var asset_name := row[1].strip_edges() if row.size() > 1 else ""
		var asset_by := row[2].strip_edges() if row.size() > 2 else ""
		var link := row[3].strip_edges() if row.size() > 3 else ""
		var license := row[4].strip_edges() if row.size() > 4 else ""

		var by_bbcode := _format_asset_by(asset_by, link)

		if list_container is GridContainer:
			# 4 columns: Used for | Asset Name | Asset by (with embedded link) | License
			_add_rich_item(used_for, true)
			_add_rich_item(asset_name, true)
			_add_rich_item(by_bbcode, true)
			_add_rich_item(license, true)
		else:
			# Single column row inside VBoxContainer
			var line := "%s — %s — %s — %s" % [used_for, asset_name, by_bbcode, license]
			_add_rich_item(line, false)

func _format_asset_by(asset_by: String, link: String) -> String:
	var display_label := asset_by if asset_by != "" else link
	if display_label == "":
		return ""
	if link != "":
		return "[url=%s]%s[/url]" % [link, display_label]
	return display_label

func _add_rich_item(bbcode_text: String, expand_horizontal: bool) -> void:
	var rtl := RichTextLabel.new()
	rtl.bbcode_enabled = true
	rtl.fit_content = true
	rtl.scroll_active = false
	rtl.text = bbcode_text
	if expand_horizontal:
		rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rtl.add_theme_color_override("default_color", Color.BLACK)
	rtl.meta_clicked.connect(_on_link_clicked)
	list_container.add_child(rtl)

func _on_link_clicked(meta: Variant) -> void:
	var url := str(meta).strip_edges()
	if url.begins_with("http://") or url.begins_with("https://"):
		OS.shell_open(url)
