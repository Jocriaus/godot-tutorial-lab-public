# SPDX-License-Identifier: MIT
extends HeroState
## Standing on the ground.


func enter(_previous: StringName) -> void:
	hero.animate(&"idle")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
