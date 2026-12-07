# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the coins collected and the run's
## time.

@onready var _coins: Label = $Strip/Coins
@onready var _time: Label = $Strip/Time


## Shows how many coins are collected, out of how many.
func show_coins(collected: int, total: int) -> void:
	_coins.text = "%d/%d" % [collected, total]


## Shows the run's time as minutes and seconds.
func show_time(seconds: float) -> void:
	_time.text = clock(seconds)


## A time in seconds as minutes and seconds, such as 1:07.
static func clock(seconds: float) -> String:
	var whole := int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [whole / 60, whole % 60]
