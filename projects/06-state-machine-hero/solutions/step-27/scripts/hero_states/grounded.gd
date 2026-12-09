# SPDX-License-Identifier: MIT
extends HeroState
## A parent state: what Idle, Run and Guard share. On the ground, jump,
## attack, dash and guard work, and running off a ledge falls. Down and
## jump on a log drops through it.


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		# The hero simply stops standing on the log: the next frame finds
		# no floor, and Fall takes over.
		if Input.is_action_pressed(&"down") and hero.on_platform():
			hero.drop_through()
		else:
			machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")
	# Held, not just pressed, so the shield goes up as soon as the hero is
	# free. Grounded runs under Guard too: no asking for it again there.
	elif Input.is_action_pressed(&"guard") and machine.state.name != &"Guard":
		machine.transition_to(&"Guard")


func physics_update(_delta: float) -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
