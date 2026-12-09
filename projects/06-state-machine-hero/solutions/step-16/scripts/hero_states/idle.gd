# SPDX-License-Identifier: MIT
extends HeroState
## Standing on the ground. Its parent, Grounded, handles the buttons and
## falling off a ledge.


func enter(_previous: StringName) -> void:
	hero.animate(&"idle")


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	if hero.direction() != 0.0:
		machine.transition_to(&"Run")
