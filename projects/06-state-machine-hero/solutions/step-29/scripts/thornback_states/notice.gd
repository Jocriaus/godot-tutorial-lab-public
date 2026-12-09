# SPDX-License-Identifier: MIT
extends ThornbackState
## Stops short at the sight of the hero: the moment's warning before a
## charge.

const NOTICE_TIME := 0.5


func enter(_previous: StringName) -> void:
	thornback.walk(0.0)
	thornback.play(&"notice")


func physics_update(_delta: float) -> void:
	if machine.time_in_state >= NOTICE_TIME:
		machine.transition_to(&"Charge")
