# SPDX-License-Identifier: MIT
extends GateState
## The stakes sink into the ground. Until they are down, the gate is solid.


func enter(_previous: StringName) -> void:
	gate.sprite.play(&"opening")
	gate.play_sound()


func physics_update(_delta: float) -> void:
	if not gate.sprite.is_playing():
		machine.transition_to(&"Open")
