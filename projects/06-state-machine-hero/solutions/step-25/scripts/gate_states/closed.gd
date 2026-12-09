# SPDX-License-Identifier: MIT
extends GateState
## Shut: solid, and nothing gets through.


func enter(_previous: StringName) -> void:
	gate.sprite.play(&"closed")
	gate.set_open(false)
