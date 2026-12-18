# SPDX-License-Identifier: MIT
class_name SeatCorner
extends PanelContainer
## One seat's corner of the HUD: a dark plate with a stripe in the seat's
## colour, the seat's number, the button its person acts with on their own
## device, or a robot for a CPU, and the seat's coins and trophies, or its
## points while a minigame plays. It shows the seat again whenever Party
## says the seat's device or score changed.

## Which seat the corner shows, from 0: seat 0 is player 1.
@export var seat := 0

@onready var _number: Label = $Lines/Who/Number
@onready var _button: PromptHint = $Lines/Who/Button
@onready var _cpu: TextureRect = $Lines/Who/Cpu
@onready var _coins: Label = $Lines/Score/Coins
@onready var _trophies: Label = $Lines/Score/Trophies
@onready var _score: HBoxContainer = $Lines/Score
@onready var _points_row: HBoxContainer = $Lines/Points
@onready var _points: Label = $Lines/Points/Count


func _ready() -> void:
	_number.text = "P%d" % (seat + 1)
	Party.device_changed.connect(_on_seat_changed)
	Party.score_changed.connect(_on_seat_changed)
	show_seat()


## Shows the seat as Party has it now.
func show_seat() -> void:
	# The plate's stripe is drawn in the key ramp: the material swaps it for
	# the seat's colour. The corner's children keep their own colours.
	material = SeatColours.material(Party.colour(seat))
	var device := Party.device(seat)
	var cpu := device == PlayerInput.NOBODY
	_cpu.visible = cpu
	_button.visible = not cpu
	if not cpu:
		_button.device = device
	_coins.text = str(Party.coins(seat))
	_trophies.text = str(Party.trophies(seat))


## Shows points from a minigame, with a star, in place of the coins and
## trophies, or the coins and trophies again for -1.
func show_points(points: int) -> void:
	_points_row.visible = points >= 0
	_score.visible = points < 0
	_points.text = str(points)


func _on_seat_changed(n: int) -> void:
	if n == seat:
		show_seat()
