# SPDX-License-Identifier: MIT
extends LevelState
## The player's turn, until every enemy in the level is beaten.


func physics_update(_delta: float) -> void:
	if level.enemies_left == 0:
		machine.transition_to(&"Cleared")
