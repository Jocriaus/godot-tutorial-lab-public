# SPDX-License-Identifier: MIT
class_name Guest
extends CharacterBody2D
## A guest at the party, seen from above: a paper doll that walks in any
## direction and faces the way it last walked, in one of four facings. Only
## its own player's device moves it, and their action button makes it wave.
## Its character says what the doll wears, and its seat's colour is on the
## doll's tee and hat.

## The guest's player pressed Action, and the guest waved.
signal waved

## Walking speed, in pixels a second.
const SPEED := 80.0
## How long a wave lasts, in seconds: once round the four frames of 0.16 s.
const WAVE_TIME := 0.64

## The device this guest's player plays with. All Devices takes them all,
## for one player alone.
@export_enum("All Devices:-1", "Key Set A:16", "Key Set B:17", "Controller 1:0",
		"Controller 2:1", "Controller 3:2", "Controller 4:3") var device := PlayerInput.ALL_DEVICES:
	set(value):
		device = value
		if input != null:
			input.device = value
## Who the guest is: the sheets its doll wears. Empty keeps the doll's own.
@export var character: Character:
	set(value):
		character = value
		if _doll != null:
			_doll.character = value
## The seat's colour, from 0, as SeatColours numbers them.
@export_range(0, 5) var colour := 0:
	set(value):
		colour = value
		if _doll != null:
			_doll.colour = value

## Which way the guest faces: "down", "up", "right" or "left", as the
## animations are named.
var facing := "down"

# How long the wave has still to run, in seconds.
var _waving := 0.0

## The guest's player's actions, from their device only.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll


func _ready() -> void:
	input.device = device
	_doll.colour = colour
	if character != null:
		_doll.character = character


func _physics_process(delta: float) -> void:
	var direction := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if input.is_action_just_pressed(&"action"):
		_waving = WAVE_TIME
		waved.emit()
	_waving = maxf(_waving - delta, 0.0)
	if direction != Vector2.ZERO:
		_waving = 0.0
		facing = _facing_for(direction)
		_doll.play("walk_" + facing)
	elif _waving > 0.0:
		_doll.play("wave_down")
	else:
		_doll.play("idle_" + facing)


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
