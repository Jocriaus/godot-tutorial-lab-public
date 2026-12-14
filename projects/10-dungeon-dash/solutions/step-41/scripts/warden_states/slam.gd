# SPDX-License-Identifier: MIT
extends WardenState
## Fists raised, then brought down: shockwaves run along the floor towards
## the hero and either side, the room shakes, and the Warden staggers.

const SOUND := preload("res://assets/audio/sfx_slam.wav")
## When the fists land, after the raise frames, in seconds.
const LAND_AT := 0.55
## How hard the camera shakes, in texels.
const SHAKE := 3.0

var _way := Vector3.BACK
var _length := 0.0
var _landed := false


func enter(_previous: StringName) -> void:
	warden.stop()
	# The waves go where the hero stands now: they can step out of the way.
	var hero := warden.nearest_hero()
	_way = warden.way_to(hero) if hero != null else Vector3.BACK
	warden.face(_way)
	_length = warden.show_action("slam")
	_landed = false


func physics_update(_delta: float) -> void:
	if not _landed and machine.time_in_state >= LAND_AT:
		_landed = true
		warden.slam(_way)
		warden.play_sound(SOUND)
		Feel.shake(SHAKE)
	if machine.time_in_state >= _length:
		machine.transition_to(&"Stagger")
