# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shots fired and allowed at the top left, the
## ball in the cup at the bottom left, and the power bar with its fire prompt
## at the bottom.

@onready var _shots: Label = $Safe/Bar/Counts/Shots
@onready var _ammo_icon: TextureRect = $Safe/Ammo/Icon
@onready var _power: TextureProgressBar = $Safe/Power


## Shows how many shots have been fired, out of the level's limit.
func show_shots(count: int, limit: int) -> void:
	_shots.text = "Shots %d/%d" % [count, limit]


## Shows the picture of the ball in the cup.
func show_ammo(icon: Texture2D) -> void:
	_ammo_icon.texture = icon


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power
