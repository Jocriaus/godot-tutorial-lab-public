# SPDX-License-Identifier: MIT
extends ThornbackState
## Walks to and fro, turning at walls and ledges, until it sees the hero.

const SPEED := 24.0


func enter(_previous: StringName) -> void:
	thornback.play(&"walk")


func physics_update(_delta: float) -> void:
	if thornback.sees_hero():
		machine.transition_to(&"Notice")
		return
	if thornback.at_wall() or thornback.at_ledge():
		thornback.turn()
	thornback.walk(SPEED)
