# SPDX-License-Identifier: MIT
extends GateState
## Down: the way is clear, and walking into it leaves the level.


func enter(_previous: StringName) -> void:
	gate.sprite.play(&"open")
	gate.set_open(true)
