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
## number each. That number also tells which controller the player used
## last, and from its name and maker, which brand it is.

## Emitted when the prompts must show their bindings again: the player
## switched between the keyboard and a controller, or a binding changed.
signal changed
## Emitted when the player picks up another controller.
signal pad_changed

## The brands of controller the prompts tell apart.
enum Brand { UNKNOWN, XBOX, PLAYSTATION, NINTENDO }
## What the player reads for each brand.
const BRAND_NAMES: Dictionary[Brand, String] = {
	Brand.UNKNOWN: "Controller",
	Brand.XBOX: "Xbox",
	Brand.PLAYSTATION: "PlayStation",
	Brand.NINTENDO: "Nintendo",
}
## The makers' USB vendor IDs: Microsoft, Sony and Nintendo.
const VENDORS: Dictionary[int, Brand] = {
	0x045E: Brand.XBOX,
	0x054C: Brand.PLAYSTATION,
	0x057E: Brand.NINTENDO,
}
## Words in a controller's name that give its layout away, for pads made by
## others in a brand's layout, or when the system gives no vendor ID.
const NAME_WORDS: Dictionary[String, Brand] = {
	"xbox": Brand.XBOX,
	"xinput": Brand.XBOX,
	"playstation": Brand.PLAYSTATION,
	"dualshock": Brand.PLAYSTATION,
	"dualsense": Brand.PLAYSTATION,
	"ps3": Brand.PLAYSTATION,
	"ps4": Brand.PLAYSTATION,
	"ps5": Brand.PLAYSTATION,
	"nintendo": Brand.NINTENDO,
	"switch": Brand.NINTENDO,
	"joy-con": Brand.NINTENDO,
}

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
## The controller used last, by its device number: -1 before any.
var pad := -1
## Its brand, and its name as the system gives it.
var brand := Brand.UNKNOWN
var controller_name := ""


func _ready() -> void:
	# Keep listening while the game is paused, so the pause menu's prompts
	# switch too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	var controller := using_controller
	# A controller counts as used for a button, or for a stick pushed past the
	# dead zone: a second controller lying on the table, its stick drifting a
	# little, doesn't take over the prompts.
	var from_pad := false
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		controller = false
	elif event is InputEventJoypadButton:
		controller = true
		from_pad = true
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		controller = true
		from_pad = true
	if from_pad and event.device != pad:
		note_pad(event.device, Input.get_joy_name(event.device), Input.get_joy_info(event.device))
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
		if device == pad:
			note_pad(-1, "", {})
			if using_controller:
				using_controller = false
				changed.emit()


## The brand of a controller, from the maker's vendor ID in `info` (as
## Input.get_joy_info() gives it) or else from words in its name.
static func brand_of(joy_name: String, info: Dictionary) -> Brand:
	# Some systems give the ID as a number, some as text.
	var vendor := str(info.get("vendor_id", "")).to_int()
	if VENDORS.has(vendor):
		return VENDORS[vendor]
	var lower := joy_name.to_lower()
	for word: String in NAME_WORDS:
		if word in lower:
			return NAME_WORDS[word]
	return Brand.UNKNOWN


## Notes the controller the player used last: `device` -1 for none.
func note_pad(device: int, joy_name: String, info: Dictionary) -> void:
	if device == pad and joy_name == controller_name:
		return
	pad = device
	controller_name = joy_name
	brand = brand_of(joy_name, info) if device >= 0 else Brand.UNKNOWN
	pad_changed.emit()


## "PlayStation (DualSense Wireless Controller)", or "none yet".
func pad_text() -> String:
	if pad < 0:
		return "none yet"
	if controller_name == "":
		return BRAND_NAMES[brand]
	return "%s (%s)" % [BRAND_NAMES[brand], controller_name]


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
