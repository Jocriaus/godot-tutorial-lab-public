# SPDX-License-Identifier: MIT
extends WardenState
## Its last hit: it crumbles into a heap of stone, tells the bus it fell, and
## is gone.

const SOUND := preload("res://assets/audio/sfx_slam.wav")

var _length := 0.0
var _gone := false


func enter(_previous: StringName) -> void:
	warden.stop()
	warden.staggered = false
	_length = warden.show_action("fall")
	_gone = false
	warden.play_sound(SOUND)


func physics_update(_delta: float) -> void:
	if _gone or machine.time_in_state < _length:
		return
	_gone = true
	warden.fell.emit()
	warden.queue_free()
