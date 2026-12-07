# SPDX-License-Identifier: MIT
class_name MenuButtons
extends VBoxContainer
## A column of menu buttons that the keyboard, a controller and the mouse all
## reach. The focused button slides right, the mouse moves the focus, and the
## focus wraps from the last button to the first, skipping disabled buttons.
## While the mouse is in use nothing is picked out for the player: a button
## lights only when the pointer is on it. The first key or controller press
## after that picks out the menu's first button.

## How far the focused button slides right, in pixels.
const SLIDE := 4.0
## How long the slide takes, in seconds.
const SLIDE_TIME := 0.08

const MOVE_SOUND: AudioStream = preload("res://assets/audio/ui_move.wav")
const CONFIRM_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

# Made once the menu is ready, so a menu that never joins the tree makes none.
@onready var _sound := AudioStreamPlayer.new()
var _focused: Button = null
var _slides: Dictionary[Button, Tween] = {}
# True after the mouse was the last thing used, in any menu.
static var _mouse_in_use := false
# The menu the player is in: the one that last took the focus.
static var _current: MenuButtons = null


func _ready() -> void:
	add_child(_sound)
	for button in _buttons():
		button.offset_transform_enabled = true
		button.focus_entered.connect(_on_focus_entered.bind(button))
		button.focus_exited.connect(_slide.bind(button, 0.0))
		button.mouse_entered.connect(_on_mouse_entered.bind(button))
		button.pressed.connect(_on_pressed.bind(button))
	_link_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		# Every menu hears this: each takes the focus off its own buttons.
		_mouse_in_use = true
		_drop_focus((event as InputEventMouse).global_position)
		return
	# Only the menu the player is in answers the keyboard or a controller,
	# so the flag the menus share changes once.
	if _current != self or not _mouse_in_use:
		return
	var stick := event as InputEventJoypadMotion
	if not (event is InputEventKey or event is InputEventJoypadButton
			or (stick != null and absf(stick.axis_value) > 0.5)):
		return
	_mouse_in_use = false
	# Back on the keyboard or a controller with nothing picked out: this
	# press picks out the first button and does nothing else.
	if is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null and event.is_pressed():
		focus_first()
		get_viewport().set_input_as_handled()


## Makes this the menu the player is in, and focuses its first button that
## isn't disabled, without the move sound. While the mouse is in use it
## focuses nothing.
func focus_first() -> void:
	_current = self
	_focused = null
	if _mouse_in_use:
		_drop_focus(get_global_mouse_position())
		return
	for button in _buttons():
		if not button.disabled:
			button.grab_focus()
			return


# Takes the focus off this menu's buttons, unless the pointer, which is at
# `pointer`, is on one.
func _drop_focus(pointer: Vector2) -> void:
	for button in _buttons():
		if button.has_focus() and not button.get_global_rect().has_point(pointer):
			button.release_focus()


## Enables or disables a button, and adds it to or takes it out of the focus
## chain.
func set_button_enabled(button: Button, enabled: bool) -> void:
	button.disabled = not enabled
	_link_focus()
	if not enabled and button.has_focus():
		focus_first()


func _buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	for child in get_children():
		if child is Button:
			buttons.append(child)
	return buttons


# Down from the last enabled button goes to the first, and up from the first
# to the last. A disabled button can't take the focus at all.
func _link_focus() -> void:
	var enabled: Array[Button] = []
	for button in _buttons():
		button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
		if not button.disabled:
			enabled.append(button)
	for i in enabled.size():
		var button := enabled[i]
		button.focus_neighbor_top = button.get_path_to(enabled[i - 1])
		button.focus_neighbor_bottom = button.get_path_to(enabled[(i + 1) % enabled.size()])


func _on_focus_entered(button: Button) -> void:
	_current = self
	if _focused != null and _focused != button:
		_play(MOVE_SOUND)
	_focused = button
	_slide(button, SLIDE)


func _on_mouse_entered(button: Button) -> void:
	if not button.disabled:
		button.grab_focus()


# A button named Back plays the back sound; every other button confirms.
func _on_pressed(button: Button) -> void:
	_play(BACK_SOUND if button.name == "Back" else CONFIRM_SOUND)


func _slide(button: Button, to: float) -> void:
	if _slides.has(button):
		_slides[button].kill()
	var tween := create_tween()
	tween.tween_property(button, "offset_transform_position:x", to, SLIDE_TIME)
	_slides[button] = tween


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
