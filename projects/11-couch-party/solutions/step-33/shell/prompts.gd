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
## last, and from its name and maker, which brand it is. With two players,
## each on their own controller, each brand can be asked for by number.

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
## The makers' USB vendor IDs: Microsoft, Sony and Nintendo, and Valve, whose
## Steam Deck controls and Steam Input controller are laid out as Xbox's.
const VENDORS: Dictionary[int, Brand] = {
	0x045E: Brand.XBOX,
	0x054C: Brand.PLAYSTATION,
	0x057E: Brand.NINTENDO,
	0x28DE: Brand.XBOX,
}
## Words in a controller's name that give its layout away, for pads made by
## others in a brand's layout, or when the system gives no vendor ID.
const NAME_WORDS: Dictionary[String, Brand] = {
	"xbox": Brand.XBOX,
	"xinput": Brand.XBOX,
	"steam": Brand.XBOX,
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

## The size of a glyph, in pixels.
const GLYPH_SIZE := 12
## Each brand's own glyphs: a row each for Xbox, PlayStation and Nintendo, in
## the order of Brand, and in each row the bottom, right, left and top
## buttons, the shoulders, the triggers, then Start and Select.
const BRAND_ICONS: Texture2D = preload("res://assets/ui/prompt_glyphs_brands.png")
## Each button's column in BRAND_ICONS. Godot names the face buttons by their
## place, not their letter: JOY_BUTTON_A is the bottom button on every pad,
## whatever is printed on it.
const BRAND_COLUMNS: Dictionary[int, int] = {
	JOY_BUTTON_A: 0,
	JOY_BUTTON_B: 1,
	JOY_BUTTON_X: 2,
	JOY_BUTTON_Y: 3,
	JOY_BUTTON_LEFT_SHOULDER: 4,
	JOY_BUTTON_RIGHT_SHOULDER: 5,
	JOY_BUTTON_START: 8,
	JOY_BUTTON_BACK: 9,
}
## What each brand prints on those buttons. A Nintendo pad has B at the
## bottom and A on the right, Y on the left and X on top.
const BRAND_BUTTONS: Dictionary[Brand, Dictionary] = {
	Brand.XBOX: {
		JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
		JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
		JOY_BUTTON_START: "Menu", JOY_BUTTON_BACK: "View",
	},
	Brand.PLAYSTATION: {
		JOY_BUTTON_A: "Cross", JOY_BUTTON_B: "Circle", JOY_BUTTON_X: "Square", JOY_BUTTON_Y: "Triangle",
		JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1",
		JOY_BUTTON_START: "Options", JOY_BUTTON_BACK: "Create",
	},
	Brand.NINTENDO: {
		JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X",
		JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R",
		JOY_BUTTON_START: "+", JOY_BUTTON_BACK: "-",
	},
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
	apply_menu_confirm()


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
	# Another brand shows other glyphs, and may confirm with another button.
	bindings_changed()


## "PlayStation (DualSense Wireless Controller)", or "none yet".
func pad_text() -> String:
	if pad < 0:
		return "none yet"
	if controller_name == "":
		return BRAND_NAMES[brand]
	return "%s (%s)" % [BRAND_NAMES[brand], controller_name]


## Tells every prompt to show its binding again, after one changed or the
## glyphs did. Resetting the bindings reloads the menus' too, so the menu
## confirm button is set again.
func bindings_changed() -> void:
	apply_menu_confirm()
	changed.emit()


## The brand whose glyphs the prompts show: the one picked in Options, or
## on Auto the brand of the controller used last.
func shown_brand() -> Brand:
	if Settings.prompt_style != Brand.UNKNOWN:
		return Settings.prompt_style as Brand
	return brand


## The brand whose glyphs a prompt for one controller shows, by its device
## number: the one picked in Options, or on Auto that controller's own, from
## its maker's ID or its name. Two players can hold two brands.
func brand_for(device: int) -> Brand:
	if Settings.prompt_style != Brand.UNKNOWN:
		return Settings.prompt_style as Brand
	if device == pad:
		return brand
	return brand_of(Input.get_joy_name(device), Input.get_joy_info(device))


## The button that confirms in menus: the bottom one, or the right one, as
## Nintendo players expect. On Auto, the right one when Nintendo glyphs show.
func confirm_button() -> JoyButton:
	var right := Settings.menu_confirm == Settings.Confirm.RIGHT
	if Settings.menu_confirm == Settings.Confirm.AUTO:
		right = shown_brand() == Brand.NINTENDO
	return JOY_BUTTON_B if right else JOY_BUTTON_A


## Binds the menus' ui_accept to the confirm button and ui_cancel to the
## other one. Only the menus read these two actions, so the game's own
## actions and their remaps stay as they are.
func apply_menu_confirm() -> void:
	var accept := confirm_button()
	_bind_button(&"ui_accept", accept)
	_bind_button(&"ui_cancel", JOY_BUTTON_A if accept == JOY_BUTTON_B else JOY_BUTTON_B)


# Puts `button` in place of every controller button bound to `action`.
func _bind_button(action: StringName, button: JoyButton) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			InputMap.action_erase_event(action, event)
	InputMap.action_add_event(action, Settings.make_button(button))


## The name on a key, such as "E". The bindings are physical keys, the key in
## that place on any keyboard, so the name comes from the player's own
## keyboard layout. A key bound on one side only, such as Right Ctrl, says
## which.
func key_label(key: InputEventKey) -> String:
	var label := OS.get_keycode_string(key.keycode)
	if key.keycode == KEY_NONE:
		label = OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(key.physical_keycode))
	match key.location:
		KEY_LOCATION_LEFT:
			return "Left " + label
		KEY_LOCATION_RIGHT:
			return "Right " + label
	return label


## A controller button's name as a brand prints it, such as "A", "Cross" or
## "RB": the shown brand, or `for_brand` if it is given.
func button_name(button: JoyButton, for_brand: int = -1) -> String:
	var names: Dictionary = BRAND_BUTTONS.get(_brand_or_shown(for_brand), {})
	if names.has(button):
		return names[button]
	if PAD_NAMES.has(button):
		return PAD_NAMES[button]
	return "Button %d" % button


## A controller button's glyph, or null if it has none: from the shown
## brand's row of BRAND_ICONS (or `for_brand`'s, if it is given), or from the
## course's glyphs for a controller of no known brand.
func button_glyph(button: JoyButton, for_brand: int = -1) -> Texture2D:
	var shown := _brand_or_shown(for_brand)
	var glyph := AtlasTexture.new()
	if shown != Brand.UNKNOWN and BRAND_COLUMNS.has(button):
		glyph.atlas = BRAND_ICONS
		glyph.region = Rect2(BRAND_COLUMNS[button] * GLYPH_SIZE, (shown - 1) * GLYPH_SIZE, GLYPH_SIZE, GLYPH_SIZE)
		return glyph
	if not PAD_GLYPHS.has(button):
		return null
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
## if it has no button: as the shown brand prints it, or `for_brand`.
func pad_name(action: StringName, for_brand: int = -1) -> String:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return ""
	return button_name((buttons[0] as InputEventJoypadButton).button_index, for_brand)


## The glyph of the controller button bound to an action, or null if it has
## no button or the button has no glyph: the shown brand's, or `for_brand`'s.
func pad_glyph(action: StringName, for_brand: int = -1) -> Texture2D:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return null
	return button_glyph((buttons[0] as InputEventJoypadButton).button_index, for_brand)


# `for_brand` as a Brand, or the shown brand for -1.
func _brand_or_shown(for_brand: int) -> Brand:
	return shown_brand() if for_brand < 0 else for_brand as Brand
