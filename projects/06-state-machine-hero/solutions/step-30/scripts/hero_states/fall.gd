# SPDX-License-Identifier: MIT
extends HeroState
## Falling, after a jump or off a ledge. It keeps what is its own, coyote
## time and the jump buffer; its parent, Airborne, steers, pulls it down,
## handles attack and dash, and lands.

## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1
## How long a fall must last to land with a thud, in seconds: a step down,
## or the first frame of a level, lands quietly.
const THUD_AFTER := 0.1
const LAND_SOUND := preload("res://assets/audio/sfx_land.wav")

var _coyote := 0.0
var _jump_buffer := 0.0


func enter(previous: StringName) -> void:
	# Running off a ledge leaves a moment to jump; jumping doesn't.
	_coyote = COYOTE_TIME if previous == &"Idle" or previous == &"Run" else 0.0
	_jump_buffer = 0.0


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			machine.transition_to(&"Jump")
		else:
			_jump_buffer = JUMP_BUFFER


func physics_update(delta: float) -> void:
	_coyote -= delta
	_jump_buffer -= delta
	if not hero.is_on_floor():
		return
	if machine.time_in_state > THUD_AFTER:
		hero.play_sound(LAND_SOUND)
	# Landing with a jump pressed just before jumps again at once.
	if _jump_buffer > 0.0:
		machine.transition_to(&"Jump")
