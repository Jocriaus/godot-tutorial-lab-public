# SPDX-License-Identifier: MIT
extends ThornbackState
## Seeing stars after running into a wall: the one state in which its
## thorns don't turn the sword aside.

const DAZED_TIME := 1.5
const DAZED_SOUND := preload("res://assets/audio/sfx_stun.wav")


func enter(_previous: StringName) -> void:
	thornback.play(&"dazed")
	thornback.show_effect(&"stars")
	thornback.play_sound(DAZED_SOUND)


func exit() -> void:
	thornback.hide_effect()


func block(_from: Vector2) -> bool:
	return false


func physics_update(_delta: float) -> void:
	if machine.time_in_state >= DAZED_TIME:
		# Away from the wall it ran into.
		thornback.turn()
		machine.transition_to(&"Patrol")
