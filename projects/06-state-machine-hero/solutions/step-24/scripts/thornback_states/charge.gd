# SPDX-License-Identifier: MIT
extends ThornbackState
## Head down, as fast as it can, horns out, until it runs into a wall (and
## is dazed), comes to a ledge, or runs out of breath.

const SPEED := 150.0
const CHARGE_TIME := 1.5
const CHARGE_SOUND := preload("res://assets/audio/sfx_charge.wav")


func enter(_previous: StringName) -> void:
	thornback.play(&"charge")
	thornback.play_sound(CHARGE_SOUND)
	thornback.horns(true)


func exit() -> void:
	thornback.horns(false)
	thornback.walk(0.0)


func physics_update(_delta: float) -> void:
	if thornback.at_wall():
		machine.transition_to(&"Dazed")
	elif thornback.at_ledge() or machine.time_in_state >= CHARGE_TIME:
		machine.transition_to(&"Patrol")
	else:
		thornback.walk(SPEED)
