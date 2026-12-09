# SPDX-License-Identifier: MIT
extends HeroState
## Rising. Together with gravity, the jump's speed gives a jump 52 pixels
## high: enough for a log three tiles up. Its parent, Airborne, steers,
## pulls it down, and handles attack and dash.

## The upward speed a jump starts with, in pixels per second.
const JUMP_SPEED := 270.0
const JUMP_SOUND := preload("res://assets/audio/sfx_jump.wav")


func enter(_previous: StringName) -> void:
	hero.velocity.y = -JUMP_SPEED
	hero.play_sound(JUMP_SOUND)


func physics_update(delta: float) -> void:
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		hero.velocity.y = move_toward(hero.velocity.y, 0.0, Hero.GRAVITY * 2.0 * delta)
	if hero.velocity.y >= 0.0:
		machine.transition_to(&"Fall")
