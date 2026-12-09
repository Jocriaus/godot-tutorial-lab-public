# SPDX-License-Identifier: MIT
extends HeroState
## A parent state: what Idle and Run share. On the ground, jump, attack and
## dash work, and running off a ledge falls.


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(_delta: float) -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
