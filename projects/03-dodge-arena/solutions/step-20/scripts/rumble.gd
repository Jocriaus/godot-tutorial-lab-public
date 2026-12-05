# SPDX-License-Identifier: MIT
extends Node
## Controller rumble. It remembers which controller sent the last input and
## pulses that one; after keyboard or mouse input it pulses nothing. An
## autoload, reached as Rumble.

## A stick must move this far to count as input from its controller.
const STICK_DEADZONE := 0.5

## The controller in use: its device number, or -1 after keyboard or mouse
## input.
var device := -1


func _ready() -> void:
	# Keep listening while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		device = -1
	elif event is InputEventJoypadButton:
		device = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		device = event.device


## Rumbles the controller in use. weak and strong are its two motors, from 0
## to 1: the weak one buzzes, the strong one thumps.
func pulse(weak: float, strong: float, seconds: float) -> void:
	if device < 0:
		return
	Input.start_joy_vibration(device, weak, strong, seconds)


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
