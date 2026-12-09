# SPDX-License-Identifier: MIT
extends HeroState
## Falling, after a jump or off a ledge, until the hero lands.

## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1

var _coyote := 0.0
var _jump_buffer := 0.0


func enter(previous: StringName) -> void:
	# Running off a ledge leaves a moment to jump; jumping doesn't.
	_coyote = COYOTE_TIME if previous == &"Idle" or previous == &"Run" else 0.0
	_jump_buffer = 0.0
	hero.animate(&"fall")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			machine.transition_to(&"Jump")
			return
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	_coyote -= delta
	_jump_buffer -= delta
	if not hero.is_on_floor():
		return
	if _jump_buffer > 0.0:
		machine.transition_to(&"Jump")
	else:
		finish()
