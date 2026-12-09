# SPDX-License-Identifier: MIT
extends HeroState
## Running on the ground. Its parent, Grounded, handles the buttons and
## falling off a ledge.


func enter(_previous: StringName) -> void:
	hero.animate(&"run")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	if hero.direction() == 0.0:
		machine.transition_to(&"Idle")
