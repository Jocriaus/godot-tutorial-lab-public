# SPDX-License-Identifier: MIT
extends WardenState
## Arms raised and its core flaring: two blobs come to its aid.

const ROAR := preload("res://assets/audio/sfx_roar.wav")
## When the blobs come, as the core flares, in seconds.
const CALL_AT := 0.54

var _length := 0.0
var _called := false


func enter(_previous: StringName) -> void:
	warden.stop()
	_length = warden.show_action("summon")
	_called = false
	warden.play_sound(ROAR)


func physics_update(_delta: float) -> void:
	if not _called and machine.time_in_state >= CALL_AT:
		_called = true
		warden.summon()
	if machine.time_in_state >= _length:
		machine.transition_to(&"Walk")
