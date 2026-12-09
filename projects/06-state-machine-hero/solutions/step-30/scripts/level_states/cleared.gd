# SPDX-License-Identifier: MIT
extends LevelState
## Every enemy is beaten. The level says so, and the gate, listening,
## opens; the player plays on until they walk through it.


func enter(_previous: StringName) -> void:
	level.cleared.emit()
	Toast.show_message("The way out is open")
