# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the coins collected and the run's
## time. With the Large text option its icons and text grow, and its layout
## spreads out to fit them.

@onready var _coins: Label = $Strip/Coins
@onready var _time: Label = $Strip/Time
@onready var _coin_icon: TextureRect = $Strip/CoinIcon
@onready var _clock_icon: TextureRect = $Strip/ClockIcon


func _ready() -> void:
	Settings.applied.connect(_fit_text)
	_fit_text()


# Places the icons and labels for the text size in use. The text itself
# grows by itself: the labels use the menu Theme, whose size the option sets.
func _fit_text() -> void:
	var large := Settings.large_text
	var icon_scale := Vector2(2, 2) if large else Vector2.ONE
	_coin_icon.scale = icon_scale
	_clock_icon.scale = icon_scale
	_coins.offset_left = 40.0 if large else 24.0
	# The time and its clock keep to the right-hand edge, however wide the
	# screen is.
	_time.offset_left = -64.0 if large else -46.0
	_clock_icon.offset_left = -84.0 if large else -66.0
	_clock_icon.offset_right = _clock_icon.offset_left + 16.0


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
