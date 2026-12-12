# SPDX-License-Identifier: MIT
extends Node
## Which kind of device the player used last, the keyboard and mouse or a
## controller, and the key or button each action is bound to, so prompts can
## show what to press. It also says when a controller is plugged in or pulled
## out. An autoload, reached as Prompts.
##
## Every input event says which device sent it in its device property. In
## Godot 4.7 the keyboard is InputEvent.DEVICE_ID_KEYBOARD (16) and the mouse
## InputEvent.DEVICE_ID_MOUSE (32); controllers are numbered from 0, one
## number each.

## Emitted when the prompts must show their bindings again: the player
## switched between the keyboard and a controller, or a binding changed.
signal changed

## Stick moves smaller than this don't count, so a resting stick that drifts
## a little doesn't switch the prompts.
const STICK_DEADZONE := 0.5

## The course's prompt glyphs, one row of 12 x 12 cells: a blank keycap to
## write a key's name on, then a glyph for each controller button.
const ICONS: Texture2D = preload("res://assets/ui/prompt_glyphs.png")
const KEYCAP := Rect2(0, 0, 12, 12)
const PAD_GLYPHS: Dictionary[int, Rect2] = {
	JOY_BUTTON_A: Rect2(12, 0, 12, 12),
	JOY_BUTTON_B: Rect2(24, 0, 12, 12),
	JOY_BUTTON_X: Rect2(36, 0, 12, 12),
	JOY_BUTTON_Y: Rect2(48, 0, 12, 12),
	JOY_BUTTON_DPAD_UP: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_DOWN: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_LEFT: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_RIGHT: Rect2(60, 0, 12, 12),
	JOY_BUTTON_LEFT_STICK: Rect2(72, 0, 12, 12),
	JOY_BUTTON_START: Rect2(84, 0, 12, 12),
	JOY_BUTTON_BACK: Rect2(96, 0, 12, 12),
}
## A name for each controller button, for the Controls list and for buttons
## the atlas has no glyph for.
const PAD_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_GUIDE: "Home",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad up",
	JOY_BUTTON_DPAD_DOWN: "D-pad down",
	JOY_BUTTON_DPAD_LEFT: "D-pad left",
	JOY_BUTTON_DPAD_RIGHT: "D-pad right",
}

## True after the player last used a controller; false after the keyboard
## or the mouse.
var using_controller := false

# The device number of the controller the player last used, or -1.
var _last_pad := -1


func _ready() -> void:
	# Keep listening while the game is paused, so the pause menu's prompts
	# switch too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	var controller := using_controller
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		controller = false
	elif event is InputEventJoypadButton:
		controller = true
		_last_pad = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		controller = true
		_last_pad = event.device
	if controller != using_controller:
		using_controller = controller
		changed.emit()


# Godot starts reading a controller the moment it is plugged in, and every
# action is bound to all devices, so a new controller works at once; this only
# tells the player. If the controller pulled out is the one the player last
# used, the prompts go back to the keyboard; pulling out another one, such as
# a second controller lying on the table, changes nothing.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		var joy_name := Input.get_joy_name(device)
		Toast.show_message("Controller connected: %s" % joy_name if joy_name != "" else "Controller connected")
	else:
		Toast.show_message("Controller disconnected")
		if using_controller and device == _last_pad:
			using_controller = false
			changed.emit()


## Tells every prompt to show its binding again, after one changed.
func bindings_changed() -> void:
	changed.emit()


## The name on a key, such as "E". The bindings are physical keys, the key in
## that place on any keyboard, so the name comes from the player's own
## keyboard layout.
func key_label(key: InputEventKey) -> String:
	if key.keycode != KEY_NONE:
		return OS.get_keycode_string(key.keycode)
	return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(key.physical_keycode))


## A controller button's name, such as "A" or "RB".
func button_name(button: JoyButton) -> String:
	if PAD_NAMES.has(button):
		return PAD_NAMES[button]
	return "Button %d" % button


## A controller button's glyph from the glyph atlas, or null if it has none.
func button_glyph(button: JoyButton) -> Texture2D:
	if not PAD_GLYPHS.has(button):
		return null
	var glyph := AtlasTexture.new()
	glyph.atlas = ICONS
	glyph.region = PAD_GLYPHS[button]
	return glyph


## The name on the key bound to an action, such as "E", or "" if it has no
## key.
func key_name(action: StringName) -> String:
	var keys := Settings.bindings(action, false)
	if keys.is_empty():
		return ""
	return key_label(keys[0] as InputEventKey)


## The name of the controller button bound to an action, such as "A", or ""
## if it has no button.
func pad_name(action: StringName) -> String:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return ""
	return button_name((buttons[0] as InputEventJoypadButton).button_index)


## The glyph of the controller button bound to an action, or null if it has
## no button or the button has no glyph.
func pad_glyph(action: StringName) -> Texture2D:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return null
	return button_glyph((buttons[0] as InputEventJoypadButton).button_index)
