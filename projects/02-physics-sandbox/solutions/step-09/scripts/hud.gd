# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shot count at the top left, and the power bar
## with its fire prompt at the bottom.

@onready var _shots: Label = $Bar/Counts/Shots
@onready var _power: TextureProgressBar = $Power


## Shows how many shots have been fired.
func show_shots(count: int) -> void:
	_shots.text = "Shots %d" % count


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power
