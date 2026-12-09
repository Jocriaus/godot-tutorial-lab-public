# SPDX-License-Identifier: MIT
extends GuardState
## The guard has caught someone: they say so with the caught signal, for the
## village to deal with, and stand still with "!" over their head. Then they
## forget it and patrol again.

## How long the guard stands still after a catch, in seconds.
@export var hold_time := 2.0


func enter(_previous: StringName) -> void:
	guard.alarmed = true
	guard.stop()
	guard.caught.emit(guard.suspect)


func exit() -> void:
	guard.forget()


func physics_update(_delta: float) -> void:
	if machine.time_in_state >= hold_time:
		machine.transition_to(&"Patrol")
