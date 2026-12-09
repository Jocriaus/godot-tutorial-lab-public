# SPDX-License-Identifier: MIT
extends HermitState
## Pushed when the hero comes near: a start at the sight of them, then he
## talks.

const NOTICE_TIME := 0.4


func enter(_previous: StringName) -> void:
	hermit.walk(0.0)
	hermit.face(hermit.hero.global_position.x)
	hermit.play(&"notice")


func physics_update(_delta: float) -> void:
	if machine.time_in_state >= NOTICE_TIME:
		# Talk takes Notice's place on top of the stack.
		machine.transition_to(&"Talk")
