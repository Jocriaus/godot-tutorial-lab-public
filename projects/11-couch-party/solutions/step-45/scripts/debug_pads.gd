# SPDX-License-Identifier: MIT
extends CanvasLayer
## A tool for trying four seats with fewer controllers, in debug builds only
## (F5 in the editor, or an export with Debug on): F9 shows a panel whose
## button plugs in a pretend controller, Pad 4. The game hears it connect
## as it would a real one, and while it's in, the keyboard plays it: I, J,
## K and L push its left stick, U presses its A button, O its B and P its
## Start. The button again unplugs it: it lets go of everything, and the
## game hears it go, as it would a real controller pulled out. An autoload,
## so it works on every screen, paused or not.

## The pretend controller's device: Pad 4, clear of the first real ones.
const DEVICE := 3
## The keys that press its buttons.
const BUTTONS: Dictionary[Key, JoyButton] = {
	KEY_U: JOY_BUTTON_A,
	KEY_O: JOY_BUTTON_B,
	KEY_P: JOY_BUTTON_START,
}
## The keys that push its stick, and which way.
const STICK: Dictionary[Key, Vector2] = {
	KEY_J: Vector2.LEFT,
	KEY_L: Vector2.RIGHT,
	KEY_I: Vector2.UP,
	KEY_K: Vector2.DOWN,
}

## Whether the pretend controller is plugged in.
var plugged_in := false

# The stick's keys held down.
var _held: Array[Key] = []

@onready var _panel: PanelContainer = $Panel
@onready var _status: Label = $Panel/Lines/Status
@onready var _plug: Button = $Panel/Lines/Plug


func _ready() -> void:
	# A release build has no pretend controllers.
	if not OS.is_debug_build():
		queue_free()
		return
	_plug.pressed.connect(_toggle_plug)


# F9 shows or hides the panel. While the pretend controller is in, its keys
# become its presses, and go no further.
func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or key.echo:
		return
	var code := key.physical_keycode
	if code == KEY_F9:
		if key.pressed:
			_panel.visible = not _panel.visible
		get_viewport().set_input_as_handled()
	elif plugged_in and BUTTONS.has(code):
		_press(BUTTONS[code], key.pressed)
		get_viewport().set_input_as_handled()
	elif plugged_in and STICK.has(code):
		if key.pressed and not _held.has(code):
			_held.append(code)
		elif not key.pressed:
			_held.erase(code)
		_push_stick()
		get_viewport().set_input_as_handled()


# Plugs the pretend controller in, or lets go of everything and unplugs it,
# and tells the game, as Input does for a real one.
func _toggle_plug() -> void:
	if plugged_in:
		for button: JoyButton in BUTTONS.values():
			_press(button, false)
		_held.clear()
		_push_stick()
	plugged_in = not plugged_in
	_status.text = "Pad 4: plugged in" if plugged_in else "Pad 4: unplugged"
	_plug.text = "Unplug Pad 4" if plugged_in else "Plug in Pad 4"
	Input.joy_connection_changed.emit(DEVICE, plugged_in)


# A press or a let-go of one of its buttons, as the game would get it.
func _press(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = DEVICE
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)


# Its left stick, pushed the way the held keys say: both axes, each -1, 0
# or 1.
func _push_stick() -> void:
	var push := Vector2.ZERO
	for code in _held:
		push += STICK[code]
	for axis: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var event := InputEventJoypadMotion.new()
		event.device = DEVICE
		event.axis = axis
		event.axis_value = push.x if axis == JOY_AXIS_LEFT_X else push.y
		Input.parse_input_event(event)
