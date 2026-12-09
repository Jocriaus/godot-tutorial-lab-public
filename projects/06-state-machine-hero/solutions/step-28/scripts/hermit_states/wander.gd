# SPDX-License-Identifier: MIT
extends HermitState
## A slow walk to a spot near home, or to home itself when he is far from
## it, for at most four seconds; then he sits again.

const SPEED := 20.0
const LONGEST := 4.0

# Where he is walking to, along x.
var _to := 0.0


func enter(previous: StringName) -> void:
	if hermit.away_from_home():
		_to = hermit.home.x
	else:
		_to = hermit.home.x + randf_range(-hermit.wander_range, hermit.wander_range)
	hermit.face(_to)
	if previous == &"Sit":
		hermit.play_then(&"stand_up", &"walk")
	else:
		hermit.play(&"walk")


func exit() -> void:
	hermit.walk(0.0)


func physics_update(_delta: float) -> void:
	if absf(_to - hermit.global_position.x) < 1.0 or hermit.blocked() \
			or machine.time_in_state >= LONGEST:
		machine.transition_to(&"Sit")
	elif hermit.animation() == &"walk":
		hermit.walk(SPEED)
	else:
		# Still getting up.
		hermit.walk(0.0)
