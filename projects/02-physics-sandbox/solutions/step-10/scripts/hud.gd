# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shot count at the top left, the power bar with
## its fire prompt at the bottom, and a banner in the middle for news such as
## "Level clear".

@onready var _shots: Label = $Bar/Counts/Shots
@onready var _power: TextureProgressBar = $Power
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text


func _ready() -> void:
	_banner.hide()


## Shows how many shots have been fired.
func show_shots(count: int) -> void:
	_shots.text = "Shots %d" % count


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power


## Shows a message in the middle of the screen.
func show_banner(text: String) -> void:
	_banner_text.text = text
	_banner.show()
