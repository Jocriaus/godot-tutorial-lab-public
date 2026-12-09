# SPDX-License-Identifier: MIT
extends ThornbackState
## Knocked back by the sword, then round to face whoever struck.

const HURT_TIME := 0.3
const KNOCKBACK := 80.0
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")


func enter(_previous: StringName) -> void:
	thornback.velocity.x = thornback.knock_direction * KNOCKBACK
	thornback.play(&"hurt")
	thornback.show_effect(&"hit")
	thornback.play_sound(HURT_SOUND)


func physics_update(delta: float) -> void:
	thornback.velocity.x = move_toward(thornback.velocity.x, 0.0, KNOCKBACK / HURT_TIME * delta)
	if machine.time_in_state >= HURT_TIME:
		# The hit came from the side it was knocked away from.
		if thornback.facing == thornback.knock_direction:
			thornback.turn()
		machine.transition_to(&"Patrol")
