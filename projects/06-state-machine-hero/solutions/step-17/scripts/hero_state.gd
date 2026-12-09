# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`.

@onready var hero := owner as Hero


## Ends a state that ends by itself: falling in the air, and on the ground
## running or standing, as the stick says.
func finish() -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
	else:
		machine.transition_to(&"Idle")
