# SPDX-License-Identifier: MIT
extends HeroState
## Running the way the stick points, until it lets go or a button acts.


func enter(_previous: StringName) -> void:
	hero.show_action("walk")


func handle_input() -> void:
	take_actions()


func physics_update(_delta: float) -> void:
	var direction := hero.input_direction()
	if direction.is_zero_approx():
		machine.transition_to(&"Idle")
	else:
		hero.walk(direction)
