# SPDX-License-Identifier: MIT
extends HermitState
## Sitting, for three to six seconds, then off for a wander. Back from
## fleeing and far from home, he gets straight up to walk home.

const SHORTEST := 3.0
const LONGEST := 6.0

var _length := 0.0


func enter(_previous: StringName) -> void:
	hermit.walk(0.0)
	hermit.play(&"sit")
	_length = randf_range(SHORTEST, LONGEST)


func physics_update(_delta: float) -> void:
	if hermit.away_from_home() or machine.time_in_state >= _length:
		machine.transition_to(&"Wander")
