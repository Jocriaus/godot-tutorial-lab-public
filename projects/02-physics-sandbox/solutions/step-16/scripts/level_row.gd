# SPDX-License-Identifier: MIT
class_name LevelRow
extends HBoxContainer
## One level in the level select: a button with the level's number and title,
## its three stars, and the fewest shots it was cleared in.

## Emitted when the player picks this level.
signal chosen(number: int)

## The star shown for each star earned, and for each one not earned yet.
@export var star_full: Texture2D
@export var star_empty: Texture2D

var _number := 0

## The button that plays the level. The level select links its focus.
@onready var button: Button = $Button
@onready var _stars: HBoxContainer = $Stars
@onready var _best: Label = $Best


func _ready() -> void:
	button.pressed.connect(func() -> void: chosen.emit(_number))


## Fills the row in. best is the level's fewest shots (0: not cleared yet).
## A level that isn't open yet shows as locked, and can't take the focus.
func show_level(number: int, info: LevelInfo, best: int, open: bool) -> void:
	_number = number
	button.text = "%d  %s" % [number, info.title]
	button.disabled = not open
	button.focus_mode = Control.FOCUS_ALL if open else Control.FOCUS_NONE
	var stars := info.stars(best)
	for i in _stars.get_child_count():
		(_stars.get_child(i) as TextureRect).texture = star_full if i < stars else star_empty
	if not open:
		_best.text = "Locked"
	elif best > 0:
		_best.text = "Best %d" % best
	else:
		_best.text = ""
