# SPDX-License-Identifier: MIT
class_name SeatCard
extends PanelContainer
## One seat on the join screen: its player number, and who holds it. A
## person's card is white, shows their character's doll in the seat's colour
## and names their device; the host's wears the crown. On the seat's own
## device, up and down pick another character and left and right another
## colour, one no other seat has. An open seat is a stone card with a CPU in
## it, in a colour of its own, until a person joins.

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
@onready var _icon: TextureRect = $Lines/Picture/Icon
@onready var _stage: Control = $Lines/Picture/Stage
@onready var _doll: Doll = $Lines/Picture/Stage/Doll
@onready var _arrows: Control = $Lines/Picture/Arrows
@onready var _name: Label = $Lines/Name
@onready var _colour_name: Label = $Lines/Colour/ColourName
@onready var _left: Control = $Lines/Colour/Left
@onready var _right: Control = $Lines/Colour/Right
@onready var _who: Label = $Lines/Who
@onready var _pick_sound: AudioStreamPlayer = $PickSound
## The seat's person's actions, from their device only.
@onready var _input: PlayerInput = $PlayerInput


func _ready() -> void:
	_number.text = "Player %d" % (seat + 1)
	# No show_seat() here: a child is ready before its parent, so the seats
	# would still be the last party's. The join screen opens them, then
	# shows every card.


func _physics_process(_delta: float) -> void:
	if _input.device == PlayerInput.NOBODY:
		return
	var picked := true
	if _input.is_action_just_pressed(&"move_up"):
		Party.next_character(seat, -1)
	elif _input.is_action_just_pressed(&"move_down"):
		Party.next_character(seat, 1)
	elif _input.is_action_just_pressed(&"move_left"):
		Party.next_colour(seat, -1)
	elif _input.is_action_just_pressed(&"move_right"):
		Party.next_colour(seat, 1)
	else:
		picked = false
	if picked:
		_pick_sound.play()
		show_seat()


## Shows the seat as Party has it now.
func show_seat() -> void:
	var device := Party.device(seat)
	var taken := device != PlayerInput.NOBODY
	# Only when it changes: a new device forgets the keys held down.
	if _input.device != device:
		_input.device = device
	add_theme_stylebox_override(&"panel", taken_style if taken else open_style)
	# The white card's header is drawn in the key ramp: the card's material
	# swaps it for the seat's colour. The card's children keep their own.
	var colour := Party.colour(seat)
	material = SeatColours.material(colour)
	_colour_name.text = SeatColours.NAMES[colour]
	if not taken:
		_icon.texture = cpu_icon
	elif Party.host() == seat:
		_icon.texture = host_icon
	else:
		_icon.texture = person_icon
	# The robot fills the open card; beside a doll, the icon is small.
	_icon.custom_minimum_size = Vector2(16, 16) if taken else Vector2(32, 32)
	_stage.visible = taken
	_arrows.visible = taken
	_left.visible = taken
	_right.visible = taken
	_name.visible = taken
	if taken:
		var character := Cast.find(Party.character(seat))
		if _doll.character != character:
			_doll.character = character
		_doll.colour = colour
		_doll.play(&"idle_down")
		_name.text = character.display_name
	_who.text = PlayerInput.name_of(device)
	for label: Label in [_name, _colour_name, _who]:
		label.add_theme_color_override(&"font_color", INK if taken else CHALK)
