# SPDX-License-Identifier: MIT
class_name Reach
extends Area2D
## The space round something the adventurer can use. While they stand in
## it, the interact action uses it: the Reach says so, and its owner decides
## what using it means.

## Emitted when the adventurer, standing in the Reach, presses interact.
signal used


func _unhandled_input(event: InputEvent) -> void:
	# The Mask finds only the adventurer, so any body inside is them.
	if event.is_action_pressed(&"interact") and has_overlapping_bodies():
		# One press uses one thing, even where two Reaches overlap.
		get_viewport().set_input_as_handled()
		used.emit()
