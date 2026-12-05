# SPDX-License-Identifier: MIT
extends Node
## Controller rumble. It remembers which controller sent the last input and
## pulses that one, as strongly as the Rumble option says; after keyboard or
## mouse input it pulses nothing. It also says when the controller in use is
## unplugged. An autoload, reached as Rumble.

## Emitted when the controller in use disconnects.
signal controller_lost

## A stick must move this far to count as input from its controller.
const STICK_DEADZONE := 0.5

## The controller in use: its device number, or -1 after keyboard or mouse
## input.
var device := -1


func _ready() -> void:
	# Keep listening while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		device = -1
	elif event is InputEventJoypadButton:
		device = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		device = event.device


# Only the controller in use matters: a second one being unplugged changes
# nothing for the player.
func _on_joy_connection_changed(joy: int, connected: bool) -> void:
	if connected or joy != device:
		return
	stop()
	device = -1
	controller_lost.emit()


## Rumbles the controller in use. weak and strong are its two motors, from 0
## to 1: the weak one buzzes, the strong one thumps.
func pulse(weak: float, strong: float, seconds: float) -> void:
	if device < 0 or Settings.rumble <= 0.0:
		return
	Input.start_joy_vibration(device, weak * Settings.rumble, strong * Settings.rumble, seconds)


## True if a connected controller has rumble motors.
func can_rumble() -> bool:
	for pad in Input.get_connected_joypads():
		if Input.has_joy_vibration(pad):
			return true
	return false


## The Options screen's Test button: a pulse on the controller in use, or,
## if the button was clicked with the mouse, on the first one that can
## rumble.
func test() -> void:
	if device < 0:
		for pad in Input.get_connected_joypads():
			if Input.has_joy_vibration(pad):
				Input.start_joy_vibration(pad, 0.5 * Settings.rumble, 1.0 * Settings.rumble, 0.4)
				return
	pulse(0.5, 1.0, 0.4)


## Stops the controller in use rumbling.
func stop() -> void:
	if device >= 0:
		Input.stop_joy_vibration(device)


## The fighter was hit.
func hurt() -> void:
	pulse(0.4, 0.8, 0.25)


## The fighter was knocked out.
func knocked_out() -> void:
	pulse(0.6, 1.0, 0.6)


## A turret blew up.
func turret_down() -> void:
	pulse(0.2, 0.6, 0.3)


## The bat knocked a shot back: a short buzz.
func deflect() -> void:
	pulse(0.3, 0.0, 0.08)
