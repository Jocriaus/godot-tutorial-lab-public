# SPDX-License-Identifier: MIT
class_name PlayerInput
extends Node
## One player's actions, read from their own device only. Godot's Input
## answers for every device at once, which is right for one player; with two,
## a press on either would move both heroes. Every input event says which
## device sent it, in InputEvent.device: a controller's number from 0, 16
## (DEVICE_ID_KEYBOARD) for the keyboard and 32 (DEVICE_ID_MOUSE) for the
## mouse. A player on one device takes only that device's presses, and asks
## Input what that device holds; the keyboard's player has the mouse too. A
## player on ALL_DEVICES plays alone, and asks Input as before, noting the
## device they last played with.

## Every device at once: the player plays alone.
const ALL_DEVICES := -1
## The keyboard; its player has the mouse too.
const KEYBOARD := InputEvent.DEVICE_ID_KEYBOARD

## The device this player plays with.
@export_enum("All Devices:-1", "Keyboard:16", "Controller 1:0", "Controller 2:1",
		"Controller 3:2", "Controller 4:3") var device := ALL_DEVICES:
	set(value):
		device = value
		_down.clear()
		_pressed.clear()

## The device the player last played with while on All Devices: the one
## they keep when a second player joins. Pause doesn't count, so a Start
## from another device can mean someone joining.
var last_device := KEYBOARD

# The actions held down on this player's device, as its events said.
var _down: Dictionary[StringName, bool] = {}
# The actions pressed on this player's device since the last physics step
# ended.
var _pressed: Dictionary[StringName, bool] = {}


func _ready() -> void:
	# Last in every physics step, after the hero and everything that reads
	# this, so a press counts for one whole step. Always, so a press in the
	# pause menu is gone by the time the game goes on.
	process_physics_priority = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Until they press something, the device they used in the menus.
	if Prompts.using_controller and Prompts.pad >= 0:
		last_device = Prompts.pad


# A press counts once, when the action goes down: a stick held over sends
# event after event, and a held key repeats.
func _input(event: InputEvent) -> void:
	if device == ALL_DEVICES:
		if from_a_device(event) and not event.is_action_pressed(&"pause") \
				and _presses_an_action(event):
			last_device = device_of(event)
		return
	if not from_a_device(event) or not owns(event.device):
		return
	for action in InputMap.get_actions():
		if event.is_action_pressed(action) and not _down.has(action):
			_down[action] = true
			_pressed[action] = true
		elif event.is_action_released(action):
			_down.erase(action)


func _physics_process(_delta: float) -> void:
	_pressed.clear()


## False for an InputEventAction: on-screen buttons and tests send those,
## and its device, 0 unless set, names no controller.
static func from_a_device(event: InputEvent) -> bool:
	return not event is InputEventAction


## The device that sent `event`, the mouse counted as the keyboard: a player
## has both.
static func device_of(event: InputEvent) -> int:
	return KEYBOARD if event.device == InputEvent.DEVICE_ID_MOUSE else event.device


## True if events from `from_device` are this player's.
func owns(from_device: int) -> bool:
	return device == ALL_DEVICES or from_device == device \
			or (device == KEYBOARD and from_device == InputEvent.DEVICE_ID_MOUSE)


## True on the physics step after the action was pressed on this player's
## device, as Input.is_action_just_pressed() is for every device.
func is_action_just_pressed(action: StringName) -> bool:
	if device == ALL_DEVICES:
		return Input.is_action_just_pressed(action)
	return _pressed.has(action)


## How far the action is held on this player's device, 0 to 1.
func get_action_strength(action: StringName) -> float:
	if device == ALL_DEVICES:
		return Input.get_action_strength(action)
	var most := 0.0
	for event in InputMap.action_get_events(action):
		most = maxf(most, _held(event, InputMap.action_get_deadzone(action)))
	return most


## The way four actions point, as Input.get_vector() gives it, from this
## player's device.
func get_vector(left: StringName, right: StringName, up: StringName, down: StringName) -> Vector2:
	if device == ALL_DEVICES:
		return Input.get_vector(left, right, up, down)
	var way := Vector2(get_action_strength(right) - get_action_strength(left),
			get_action_strength(down) - get_action_strength(up))
	return way.limit_length(1.0)


# True if `event` presses any action.
static func _presses_an_action(event: InputEvent) -> bool:
	for action in InputMap.get_actions():
		if event.is_action_pressed(action):
			return true
	return false


# How far one of an action's bindings is held on this player's device: Input
# keeps each controller's buttons and sticks by its number.
func _held(binding: InputEvent, deadzone: float) -> float:
	if binding is InputEventKey and device == KEYBOARD:
		var key := binding as InputEventKey
		if key.physical_keycode != KEY_NONE:
			return 1.0 if Input.is_physical_key_pressed(key.physical_keycode) else 0.0
		return 1.0 if Input.is_key_pressed(key.keycode) else 0.0
	if binding is InputEventMouseButton and device == KEYBOARD:
		return 1.0 if Input.is_mouse_button_pressed((binding as InputEventMouseButton).button_index) else 0.0
	if binding is InputEventJoypadButton and device != KEYBOARD:
		return 1.0 if Input.is_joy_button_pressed(device, (binding as InputEventJoypadButton).button_index) else 0.0
	if binding is InputEventJoypadMotion and device != KEYBOARD:
		var motion := binding as InputEventJoypadMotion
		var along := Input.get_joy_axis(device, motion.axis) * signf(motion.axis_value)
		return clampf(inverse_lerp(deadzone, 1.0, along), 0.0, 1.0)
	return 0.0
