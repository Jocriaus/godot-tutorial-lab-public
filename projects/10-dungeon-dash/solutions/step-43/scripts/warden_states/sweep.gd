# SPDX-License-Identifier: MIT
extends WardenState
## A wide swing of its arm towards the hero: as the arm passes, it strikes
## every hero in the Sweep's arc, once. A dodge roll goes through it.

const SOUND := preload("res://assets/audio/sfx_swing_3.wav")
## When the arm passes, after the wind-up and the first swing frame, in
## seconds.
const STRIKE_AT := 0.26

var _length := 0.0
var _struck := false


func enter(_previous: StringName) -> void:
	warden.stop()
	var hero := warden.nearest_hero()
	if hero != null:
		warden.face(warden.way_to(hero))
	_length = warden.show_action("sweep")
	_struck = false
	warden.play_sound(SOUND)


func physics_update(_delta: float) -> void:
	if not _struck and machine.time_in_state >= STRIKE_AT:
		_struck = true
		warden.sweep()
	if machine.time_in_state >= _length:
		machine.transition_to(&"Walk")
