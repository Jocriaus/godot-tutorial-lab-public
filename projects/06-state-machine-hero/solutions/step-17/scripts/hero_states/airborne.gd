# SPDX-License-Identifier: MIT
extends HeroState
## A parent state: what Jump and Fall share. In the air, the hero steers and
## falls, attack and dash work, and touching the ground lands.


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	if hero.is_on_floor():
		finish()
