# SPDX-License-Identifier: MIT
extends HeroState
## Behind the shield, standing still, for as long as guard is held. A hit
## from the front is blocked and pushes the hero back; from behind, the
## shield can't help. Its parent, Grounded, keeps jump, attack, dash and
## falling off a ledge.

## How hard a blocked hit pushes the hero back, in pixels per second.
const PUSH_BACK := 120.0
const GUARD_SOUND := preload("res://assets/audio/sfx_guard.wav")


func handle_input() -> void:
	if not Input.is_action_pressed(&"guard"):
		finish()


func physics_update(delta: float) -> void:
	hero.slow_down(delta)


func block(from: Vector2) -> bool:
	# The shield faces the way the hero does.
	if signf(from.x - hero.global_position.x) != hero.facing:
		return false
	hero.velocity.x = -hero.facing * PUSH_BACK
	hero.play_sound(GUARD_SOUND)
	return true
