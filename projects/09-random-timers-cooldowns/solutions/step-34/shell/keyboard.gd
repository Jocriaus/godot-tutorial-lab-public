# SPDX-License-Identifier: MIT
class_name OnScreenKeyboard
extends Control
## A keyboard on the screen, for typing a name with a controller alone: the
## letters A to Z in rows of seven, with Space, Delete and Done below, and
## a row of digits above them when open() asks for one. Every
## key is a Button made in code. The shoulder buttons delete and add a
## space, Start is Done, and the cancel button backs out. A real keyboard
## types straight in, and Enter is Done. Open it with open(); it emits
## submitted with the text, or canceled, and then answered either way.
##
## Run on its own (F6), it opens itself and prints what it gives back.

signal submitted(text: String)
signal canceled
## Emitted after submitted or canceled: the text, or null when the player
## backed out. One signal for both, so a menu can await the answer.
signal answered(text: Variant)

## The letter keys, row by row. Space, Delete and Done make the last row.
const ROWS: Array[String] = ["ABCDEFG", "HIJKLMN", "OPQRSTU", "VWXYZ"]
## The digit keys, a row above the letters, shown only when asked for.
const DIGITS := "1234567890"
## The longest text it takes, unless open() asks for another length.
const MOST_LETTERS := 10
## A letter key's smallest size, and the gap between keys, in pixels.
const KEY_SIZE := Vector2(16, 16)
const GAP := 2
## How big a key jumps when it types, and how long it takes to settle.
const BOUNCE := Vector2(1.3, 1.3)
const BOUNCE_TIME := 0.2
## Where the key pictures are in ui_focus.png, the course's sheet for the
## focus cursor and the keyboard: normal, lit, pressed; and the frame round
## the text.
const KEY_REGIONS: Array[Rect2] = [Rect2(32, 0, 16, 16), Rect2(48, 0, 16, 16), Rect2(64, 0, 16, 16)]
const FIELD_REGION := Rect2(80, 0, 16, 16)
## The letters' colour on a grey key; a lit key keeps the theme's.
const INK := Color(0.08, 0.09, 0.28)
const ICONS: Texture2D = preload("res://assets/ui/ui_focus.png")
const KEY_SOUND: AudioStream = preload("res://assets/audio/sfx_key.wav")
const DELETE_SOUND: AudioStream = preload("res://assets/audio/sfx_delete.wav")
const DONE_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

## The text typed so far.
var text := ""
## The longest text it takes this time.
var most_letters := MOST_LETTERS

# The key for each letter, and " " for Space.
var _keys: Dictionary[String, Button] = {}
var _delete_key: Button
var _done_key: Button
var _digit_row: HBoxContainer
# The keys row by row, how many letters wide each key is, and the column
# under the middle of each (the letters are columns 0 to 6), for moving the
# focus up and down.
var _rows: Array[Array] = []
var _widths: Dictionary[Button, int] = {}
var _middles: Dictionary[Button, float] = {}

@onready var _heading: Label = $Panel/Box/Top/Heading
@onready var _field: Label = $Panel/Box/Top/Field
@onready var _rows_box: VBoxContainer = $Panel/Box/Rows
@onready var _hints: HBoxContainer = $Panel/Box/Hints
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	hide()
	_field.add_theme_stylebox_override(&"normal", _picture(FIELD_REGION))
	_digit_row = _add_row()
	for column in DIGITS.length():
		var digit := DIGITS[column]
		var key := _add_key(_digit_row, digit, column, 1)
		key.pressed.connect(_type.bind(digit))
		_keys[digit] = key
	for letters in ROWS:
		var row := _add_row()
		for column in letters.length():
			var letter := letters[column]
			var key := _add_key(row, letter, column, 1)
			key.pressed.connect(_type.bind(letter))
			_keys[letter] = key
	var last := _add_row()
	var space := _add_key(last, "Space", 0, 3)
	space.pressed.connect(_type.bind(" "))
	_keys[" "] = space
	_delete_key = _add_key(last, "Delete", 3, 2)
	_delete_key.pressed.connect(_delete)
	_done_key = _add_key(last, "Done", 5, 2)
	_done_key.pressed.connect(_done)
	if get_tree().current_scene == self:
		submitted.connect(func(typed: String) -> void: print("submitted: ", typed))
		canceled.connect(func() -> void: print("canceled"))
		open.call_deferred("Type a name")


# Every key press that types or ends the typing comes here first, before
# the menus behind: a letter on a real keyboard would otherwise move the
# focus, and Space or Enter would press the focused key.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var letter := _letter_of(event)
	if event.is_action_pressed(&"text_delete", true):
		_delete()
	elif event.is_action_pressed(&"text_space", true):
		_type(" ")
	elif event.is_action_pressed(&"text_done"):
		_done()
	elif event.is_action_pressed(&"ui_cancel"):
		_cancel()
	elif letter != "":
		_type(letter)
	else:
		return
	get_viewport().set_input_as_handled()


## Shows the keyboard with a heading, such as "Name this slot", and the
## text to start from, and focuses A. with_digits adds the row of digits;
## most is the longest text it takes. With Large text there is no room for
## the button prompts: Space, Delete and Done are keys too.
func open(heading: String, start_text := "", with_digits := false, most := MOST_LETTERS) -> void:
	_heading.text = heading
	most_letters = most
	_digit_row.visible = with_digits
	# The focus moves only between the rows on show.
	_link_keys()
	text = start_text.left(most_letters)
	_show_text()
	_hints.visible = not Settings.large_text
	_size_keys()
	show()
	_keys["A"].grab_focus()


func _type(letter: String) -> void:
	if text.length() >= most_letters:
		return
	text += letter
	_show_text()
	_bounce(_keys[letter])
	_play(KEY_SOUND)


func _delete() -> void:
	if text.is_empty():
		return
	text = text.left(-1)
	_show_text()
	_bounce(_delete_key)
	_play(DELETE_SOUND)


func _done() -> void:
	_play(DONE_SOUND)
	hide()
	submitted.emit(text.strip_edges())
	answered.emit(text.strip_edges())


func _cancel() -> void:
	_play(BACK_SOUND)
	hide()
	canceled.emit()
	answered.emit(null)


# The text, with a line after it while there is room for more.
func _show_text() -> void:
	_field.text = text + ("_" if text.length() < most_letters else "")


func _add_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP)
	_rows_box.add_child(row)
	_rows.append([])
	return row


# A key `width` letters wide, its left side over `column`.
func _add_key(row: HBoxContainer, label: String, column: int, width: int) -> Button:
	var key := Button.new()
	key.text = label
	key.add_theme_stylebox_override(&"normal", _picture(KEY_REGIONS[0]))
	key.add_theme_stylebox_override(&"hover", _picture(KEY_REGIONS[1]))
	key.add_theme_stylebox_override(&"focus", _picture(KEY_REGIONS[1]))
	key.add_theme_stylebox_override(&"pressed", _picture(KEY_REGIONS[2]))
	key.add_theme_stylebox_override(&"hover_pressed", _picture(KEY_REGIONS[2]))
	for state: StringName in [&"font_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		key.add_theme_color_override(state, INK)
	# A lit key shows the focus; the focus cursor's hand would cover the
	# key beside it, so the keys join the group it leaves alone.
	key.add_to_group(&"no_cursor")
	# 4.7's transform offsets: the key can grow and shrink round its middle
	# without moving any other key in the row.
	key.offset_transform_enabled = true
	key.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	key.mouse_entered.connect(key.grab_focus)
	row.add_child(key)
	_rows[-1].append(key)
	_widths[key] = width
	_middles[key] = column + (width - 1) / 2.0
	return key


# Every letter key takes the width of the widest letter, at least KEY_SIZE,
# so the columns stay in line when Large text makes M and W wider than I.
# A wide key spans that many letters and the gaps between them.
func _size_keys() -> void:
	var letter_width := KEY_SIZE.x
	for key: Button in _widths:
		if _widths[key] == 1:
			letter_width = maxf(letter_width, key.get_minimum_size().x)
	for key: Button in _widths:
		var width := _widths[key]
		key.custom_minimum_size = Vector2(width * letter_width + (width - 1) * GAP, KEY_SIZE.y)


# Left and right go along a row, up and down to the key nearest above or
# below; every edge wraps round. A hidden row is left out.
func _link_keys() -> void:
	var rows := _rows.filter(func(row: Array) -> bool: return (row[0] as Control).get_parent().visible)
	for r in rows.size():
		var row: Array = rows[r]
		for i in row.size():
			var key: Button = row[i]
			key.focus_neighbor_left = key.get_path_to(row[i - 1])
			key.focus_neighbor_right = key.get_path_to(row[(i + 1) % row.size()])
			key.focus_neighbor_top = key.get_path_to(_nearest(rows[r - 1], key))
			key.focus_neighbor_bottom = key.get_path_to(_nearest(rows[(r + 1) % rows.size()], key))


func _nearest(row: Array, key: Button) -> Button:
	var best: Button = row[0]
	for other: Button in row:
		if absf(_middles[other] - _middles[key]) < absf(_middles[best] - _middles[key]):
			best = other
	return best


# A nine-slice picture from ui_focus.png, for a key or the text's frame.
func _picture(region: Rect2) -> StyleBoxTexture:
	var picture := AtlasTexture.new()
	picture.atlas = ICONS
	picture.region = region
	var style := StyleBoxTexture.new()
	style.texture = picture
	style.set_texture_margin_all(5)
	style.set_content_margin_all(3)
	return style


# The letter or digit a real keyboard's key types, in capitals, or "" if
# no key on show types it.
func _letter_of(event: InputEvent) -> String:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.unicode == 0 or key.ctrl_pressed or key.alt_pressed:
		return ""
	var letter := char(key.unicode).to_upper()
	return letter if _keys.has(letter) and letter != " " and _keys[letter].is_visible_in_tree() else ""


# The key grows, then settles back: 4.7 scales it about its middle.
func _bounce(key: Button) -> void:
	key.offset_transform_scale = BOUNCE
	var tween := key.create_tween()
	tween.tween_property(key, "offset_transform_scale", Vector2.ONE, BOUNCE_TIME) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
