# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`.

@onready var hero := owner as Hero


## Starts a swing or a dodge if its button was just pressed. Idle and Run
## both call it, so the hero can act standing or running.
func take_actions() -> void:
	if hero.input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif hero.input.is_action_just_pressed(&"dodge"):
		machine.transition_to(&"Dodge")


## Ends a state that ends by itself: running if the stick says so, else
## standing.
func finish() -> void:
	if hero.input_direction().is_zero_approx():
		machine.transition_to(&"Idle")
	else:
		machine.transition_to(&"Run")
