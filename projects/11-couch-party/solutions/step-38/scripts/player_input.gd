# SPDX-License-Identifier: MIT
class_name PlayerInput
extends Node
## One player's actions, read from their own device only. Godot's Input
## answers for every device at once, which is right for one player; with two,
## a press on either would move both guests. Every input event says which
## device sent it, in InputEvent.device: a controller's number from 0, 16
## (DEVICE_ID_KEYBOARD) for the keyboard and 32 (DEVICE_ID_MOUSE) for the
## mouse, which no guest uses. A player on one device takes only that
## device's presses, and asks Input what that device holds. A player on
## ALL_DEVICES plays alone, and asks Input as before.
##
## Two players can share the keyboard. Every key sends device 16, so the
## keys tell them apart: key set A plays the actions themselves (W, A, S, D,
## F, Escape), and key set B plays actions of its own, named "b_" and the
## action (the arrows, Right Ctrl, Backspace).
##
## A CPU plays a guest with no device, NOBODY: its brain works the same
## actions through steer and press(), as a pair of hands would, so the guest
## can't tell a CPU from a person.

## Every device at once: the player plays alone.
const ALL_DEVICES := -1
## The keyboard, playing key set A.
const KEYBOARD := InputEvent.DEVICE_ID_KEYBOARD
## The keyboard, playing key set B. No event carries this number: set B's
## keys send 16, as every key does.
const KEY_SET_B := 17
## No device at all: the guest of a seat a CPU plays, which no press moves,
## only its brain.
const NOBODY := -2

## The device this player plays with: ALL_DEVICES, KEYBOARD, KEY_SET_B, a
## controller's number from 0, or NOBODY.
var device := ALL_DEVICES:
	set(value):
		device = value
		_down.clear()
		_pressed.clear()
		steer = Vector2.ZERO

## Where a CPU's brain points the stick, for a player with no device: the
## way get_vector() gives, up to 1 long. Nothing else moves it.
var steer := Vector2.ZERO

# The actions held down on this player's device, as its events said, so a
# held stick, which sends event after event, or a key that repeats, counts
# as one press.
var _down: Dictionary[StringName, bool] = {}
# The actions pressed on this player's device since the last physics step
# ended.
var _pressed: Dictionary[StringName, bool] = {}


func _ready() -> void:
	# Last in every physics step, after the guest and everything that reads
	# this, so a press counts for one whole step. Always, so a key let go
	# while the game is paused still counts as let go.
	process_physics_priority = 100
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	# An InputEventAction comes from a test or an on-screen button: its
	# device, 0 unless set, names no controller.
	var sender := KEYBOARD if device == KEY_SET_B else device
	if device == ALL_DEVICES or event.device != sender or event is InputEventAction:
		return
	for action in InputMap.get_actions():
		if event.is_action_pressed(action) and not _down.has(action):
			_down[action] = true
			_pressed[action] = true
		elif event.is_action_released(action):
			_down.erase(action)


func _physics_process(_delta: float) -> void:
	_pressed.clear()


## The device that pressed `action` with this event, as a player's device is
## numbered here, or NOBODY if the event is no press of it. A key of key set
## B presses set B's own action, "b_" and the action, so it comes back as
## KEY_SET_B, though the event says 16.
static func pressed_by(event: InputEvent, action: StringName) -> int:
	if event is InputEventAction:
		return NOBODY
	if event.is_action_pressed(action):
		return event.device
	var set_b := StringName("b_" + action)
	if InputMap.has_action(set_b) and event.is_action_pressed(set_b):
		return KEY_SET_B
	return NOBODY


## A player's device by name, as the join screen shows it.
static func name_of(player_device: int) -> String:
	match player_device:
		KEYBOARD:
			return "Key Set A"
		KEY_SET_B:
			return "Key Set B"
		ALL_DEVICES:
			return "All Devices"
		NOBODY:
			return "CPU"
	return "Pad %d" % (player_device + 1)


## Presses an action for this physics step, as a CPU's brain does for a
## player with no device.
func press(action: StringName) -> void:
	_pressed[action] = true


## True on the physics step after the action was pressed on this player's
## device, as Input.is_action_just_pressed() is for every device.
func is_action_just_pressed(action: StringName) -> bool:
	if device == ALL_DEVICES:
		return Input.is_action_just_pressed(action)
	return _pressed.has(_own(action))


## How far the action is held on this player's device, 0 to 1.
func get_action_strength(action: StringName) -> float:
	if device == ALL_DEVICES:
		return Input.get_action_strength(action)
	var most := 0.0
	for binding in InputMap.action_get_events(_own(action)):
		most = maxf(most, _held(binding, InputMap.action_get_deadzone(_own(action))))
	return most


## The way four actions point, as Input.get_vector() gives it, from this
## player's device.
func get_vector(left: StringName, right: StringName, up: StringName, down: StringName) -> Vector2:
	if device == ALL_DEVICES:
		return Input.get_vector(left, right, up, down)
	if device == NOBODY:
		return steer.limit_length(1.0)
	var way := Vector2(get_action_strength(right) - get_action_strength(left),
			get_action_strength(down) - get_action_strength(up))
	return way.limit_length(1.0)


# The action this player plays for `action`: key set B's own, "b_" and the
# action, or the action itself.
func _own(action: StringName) -> StringName:
	return StringName("b_" + action) if device == KEY_SET_B else action


# How far one of an action's bindings is held on this player's device. Input
# keeps the keyboard's keys, and each controller's buttons and sticks by its
# number.
func _held(binding: InputEvent, deadzone: float) -> float:
	var on_keyboard := device == KEYBOARD or device == KEY_SET_B
	if binding is InputEventKey and on_keyboard:
		var key := binding as InputEventKey
		if key.physical_keycode != KEY_NONE:
			return 1.0 if Input.is_physical_key_pressed(key.physical_keycode) else 0.0
		return 1.0 if Input.is_key_pressed(key.keycode) else 0.0
	if binding is InputEventJoypadButton and not on_keyboard:
		return 1.0 if Input.is_joy_button_pressed(device, (binding as InputEventJoypadButton).button_index) else 0.0
	if binding is InputEventJoypadMotion and not on_keyboard:
		var motion := binding as InputEventJoypadMotion
		var along := Input.get_joy_axis(device, motion.axis) * signf(motion.axis_value)
		return clampf(inverse_lerp(deadzone, 1.0, along), 0.0, 1.0)
	return 0.0
