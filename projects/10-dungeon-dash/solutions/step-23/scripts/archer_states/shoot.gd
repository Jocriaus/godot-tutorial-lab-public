# SPDX-License-Identifier: MIT
extends ArcherState
## Lets the arrow go along the aim, and lowers the bow.

const SOUND := preload("res://assets/audio/sfx_arrow.wav")
## When the arrow leaves the bow, in seconds: the end of the first frame.
const LOOSE_AT := 0.07

var _time := 0.0
var _length := 0.0
var _loosed := false


func enter(_previous: StringName) -> void:
	archer.stop()
	_time = 0.0
	_loosed = false
	_length = archer.show_action("shoot")


func physics_update(delta: float) -> void:
	_time += delta
	if not _loosed and _time >= LOOSE_AT:
		_loosed = true
		archer.loose()
		archer.play_sound(SOUND)
	if _time >= _length:
		machine.transition_to(&"Watch")
