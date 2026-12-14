# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword, feet planted. A press during a swing chains the
## next one, up to three: the machine restarts this state, and enter() sees
## it came from itself.

## The most swings in a row.
const HITS := 3
const SWINGS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_swing_1.wav"),
	preload("res://assets/audio/sfx_swing_2.wav"),
	preload("res://assets/audio/sfx_swing_3.wav"),
]

var _hit := 0
var _left := 0.0
var _chained := false


func enter(previous: StringName) -> void:
	# A restart from a swing is the next swing of the combo; anything else
	# starts a new one.
	_hit = _hit + 1 if previous == &"Attack" else 1
	_chained = false
	hero.stop()
	_left = hero.show_action("attack_%d" % _hit)
	hero.play_sound(SWINGS[_hit - 1])


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack") and _hit < HITS:
		_chained = true


func physics_update(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		if _chained:
			machine.restart()
		else:
			finish()
