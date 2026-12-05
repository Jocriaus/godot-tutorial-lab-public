# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shot count at the top left, the ball in the cup
## at the bottom left, the power bar with its fire prompt at the bottom, and
## a banner at the top for news such as "Level clear".

@onready var _shots: Label = $Bar/Counts/Shots
@onready var _ammo_icon: TextureRect = $Ammo/Icon
@onready var _power: TextureProgressBar = $Power
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text


func _ready() -> void:
	_banner.hide()


## Shows how many shots have been fired.
func show_shots(count: int) -> void:
	_shots.text = "Shots %d" % count


## Shows the picture of the ball in the cup.
func show_ammo(icon: Texture2D) -> void:
	_ammo_icon.texture = icon


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power


## Shows a message in the middle of the screen.
func show_banner(text: String) -> void:
	_banner_text.text = text
	_banner.show()
