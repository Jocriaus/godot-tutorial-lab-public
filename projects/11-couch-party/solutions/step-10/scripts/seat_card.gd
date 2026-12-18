# SPDX-License-Identifier: MIT
class_name SeatCard
extends PanelContainer
## One seat on the join screen: its player number, and who holds it. A
## person's card is white and names their device; the host's wears the
## crown. An open seat is a stone card with a CPU in it, until a person
## joins.

## Text on the white card: dark ink.
const INK := Color(0.0784314, 0.0941176, 0.278431)
## Text on the stone card: the theme's own light grey.
const CHALK := Color(0.917647, 0.92549, 0.960784)

## Which seat the card shows, from 0: seat 0 is player 1.
@export var seat := 0
## The card while a person holds the seat.
@export var taken_style: StyleBox
## The card while the seat is open.
@export var open_style: StyleBox
## The icon for the host, for anyone else seated, and for an open seat.
@export var host_icon: Texture2D
@export var person_icon: Texture2D
@export var cpu_icon: Texture2D

@onready var _number: Label = $Lines/Number
@onready var _icon: TextureRect = $Lines/Icon
@onready var _who: Label = $Lines/Who
@onready var _role: Label = $Lines/Role


func _ready() -> void:
	_number.text = "Player %d" % (seat + 1)
	show_seat()


## Shows the seat as Party has it now.
func show_seat() -> void:
	var device := Party.device(seat)
	var taken := device != PlayerInput.NOBODY
	var host := taken and Party.host() == seat
	add_theme_stylebox_override(&"panel", taken_style if taken else open_style)
	if host:
		_icon.texture = host_icon
		_role.text = "Host"
	elif taken:
		_icon.texture = person_icon
		_role.text = "Joined"
	else:
		_icon.texture = cpu_icon
		_role.text = "Open"
	_who.text = PlayerInput.name_of(device)
	for label: Label in [_who, _role]:
		label.add_theme_color_override(&"font_color", INK if taken else CHALK)
