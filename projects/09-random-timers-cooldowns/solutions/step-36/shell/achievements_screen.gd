# SPDX-License-Identifier: MIT
class_name AchievementsScreen
extends Control
## The achievements, opened from the title: one row for each in
## Achievements.LIST, with its badge and name. An unlocked one is in colour
## with what it was for; a locked one is grey, with a bar for how far it has
## got; a hidden one shows "???" until it unlocks. The rows are buttons, so
## the keyboard and a controller move down the list, and the list scrolls to
## follow them.

signal closed

## How tall a row is, in pixels: the 24 pixel badge and a little room.
const ROW_HEIGHT := 28.0
## How a locked row is tinted.
const LOCKED_TINT := Color(0.55, 0.55, 0.62)
## The badge a hidden achievement shows until it unlocks.
const LOCKED_REGION := Rect2(96, 24, 24, 24)
const BADGES := preload("res://assets/ui/achievements.png")

# Each achievement's row, by its id.
var _rows: Dictionary[StringName, Button] = {}
var _locked_badge := AtlasTexture.new()

@onready var _heading: Label = $Panel/Column/Heading
@onready var _scroll: ScrollContainer = $Panel/Column/Scroll
@onready var _list: VBoxContainer = $Panel/Column/Scroll/List
@onready var _back: Button = $Panel/Column/Back


func _ready() -> void:
	hide()
	_locked_badge.atlas = BADGES
	_locked_badge.region = LOCKED_REGION
	for achievement in Achievements.LIST:
		_rows[achievement.id] = _add_row(achievement)
	_back.pressed.connect(close)
	_back.mouse_entered.connect(_back.grab_focus)
	_link_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the list as it stands now, from the top, the first row focused.
func open() -> void:
	var unlocked := 0
	for achievement in Achievements.LIST:
		_show_row(_rows[achievement.id], achievement)
		if Achievements.is_unlocked(achievement):
			unlocked += 1
	_heading.text = "Achievements  %d of %d" % [unlocked, Achievements.LIST.size()]
	show()
	_scroll.scroll_vertical = 0
	_rows[Achievements.LIST[0].id].grab_focus()


func close() -> void:
	hide()
	closed.emit()


# A row is a button, so it can take the focus, holding a line: the badge,
# then the name over either the words or a bar and a count.
func _add_row(achievement: AchievementData) -> Button:
	var row := Button.new()
	row.name = achievement.id
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	row.mouse_entered.connect(row.grab_focus)
	var line := HBoxContainer.new()
	line.name = "Line"
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 2)
	line.add_theme_constant_override(&"separation", 4)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	var badge := TextureRect.new()
	badge.name = "Badge"
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(badge)
	var text := VBoxContainer.new()
	text.add_theme_constant_override(&"separation", 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(text)
	var title := Label.new()
	title.name = "Title"
	text.add_child(title)
	var words := Label.new()
	words.name = "Words"
	text.add_child(words)
	var progress := HBoxContainer.new()
	progress.name = "Progress"
	text.add_child(progress)
	var bar := ProgressBar.new()
	bar.name = "Bar"
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(120, 6)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress.add_child(bar)
	var count := Label.new()
	count.name = "Count"
	progress.add_child(count)
	for child in line.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_child(row)
	return row


# Fills a row in: in colour with its words once unlocked; grey with a bar
# while locked; and "???" while a hidden one is locked.
func _show_row(row: Button, achievement: AchievementData) -> void:
	var unlocked := Achievements.is_unlocked(achievement)
	var secret := achievement.hidden and not unlocked
	(row.find_child("Badge", true, false) as TextureRect).texture = _locked_badge if secret else achievement.icon
	(row.find_child("Title", true, false) as Label).text = "???" if secret else achievement.title
	var words := row.find_child("Words", true, false) as Label
	words.text = "???" if secret else achievement.description
	words.visible = unlocked or secret
	var progress := row.find_child("Progress", true, false) as Control
	progress.visible = not unlocked and not secret
	var bar := row.find_child("Bar", true, false) as ProgressBar
	bar.max_value = achievement.goal
	bar.value = Achievements.progress(achievement)
	(row.find_child("Count", true, false) as Label).text = "%d/%d" % [bar.value, achievement.goal]
	(row.find_child("Line", true, false) as Control).modulate = Color.WHITE if unlocked else LOCKED_TINT


# Down from the last row goes to Back, and from Back to the first row; up
# goes the other way. Left and right stay put.
func _link_focus() -> void:
	var items: Array[Control] = []
	for row in _rows.values():
		items.append(row)
	items.append(_back)
	for i in items.size():
		var item := items[i]
		item.focus_neighbor_top = item.get_path_to(items[i - 1])
		item.focus_neighbor_bottom = item.get_path_to(items[(i + 1) % items.size()])
		item.focus_neighbor_left = ^"."
		item.focus_neighbor_right = ^"."
