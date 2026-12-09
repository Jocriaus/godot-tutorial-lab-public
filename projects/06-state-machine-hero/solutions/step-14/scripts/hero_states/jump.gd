# SPDX-License-Identifier: MIT
extends HeroState
## Rising. Together with gravity, the jump's speed gives a jump 52 pixels
## high: enough for a log three tiles up.

## The upward speed a jump starts with, in pixels per second.
const JUMP_SPEED := 270.0


func enter(_previous: StringName) -> void:
	hero.velocity.y = -JUMP_SPEED
	hero.animate(&"jump")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		hero.velocity.y = move_toward(hero.velocity.y, 0.0, Hero.GRAVITY * 2.0 * delta)
	if hero.velocity.y >= 0.0:
		machine.transition_to(&"Fall")
