# SPDX-License-Identifier: MIT
extends HeroState
## Standing still, until the stick moves or a button acts.


func enter(_previous: StringName) -> void:
	hero.show_action("idle")


func handle_input() -> void:
	take_actions()


func physics_update(_delta: float) -> void:
	hero.stop()
	if not hero.input_direction().is_zero_approx():
		machine.transition_to(&"Run")
