# SPDX-License-Identifier: MIT
class_name SeatCard
extends PanelContainer
## One seat on the join screen: its player number, and who holds it. A
## person's card is white, shows their character's doll in the seat's colour
## and names their device; the host's wears the crown. On the seat's own
## device, up and down pick another character and left and right another
## colour, one no other seat has. An open seat is a stone card with a CPU in
## it, in a colour of its own, until a person joins. In a party carried on,
## every seat keeps its character and colour: an open card shows its guest
## faded, waiting for its person or played by a CPU, and left and right
## move a person to another open seat.

## The seat's person moved to another seat: every card shows its seat again.
signal moved

## Text on the white card: dark ink.
const INK := Color(0.0784314, 0.0941176, 0.278431)
## Text on the stone card: the theme's own light grey.
const CHALK := Color(0.917647, 0.92549, 0.960784)
## An open seat's guest, in a party carried on: half seen.
const FADED := Color(1, 1, 1, 0.5)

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

# True from when a person arrives in this seat until they let go of left and
# right: a stick still held from the push that moved them here mustn't move
# them on again.
var _arriving := false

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
	if Party.has_started():
		_move_seat()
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
	# A party carried on shows every seat's guest, as each keeps its own.
	var kept := Party.has_started()
	# Only when it changes: a new device forgets the keys held down.
	if _input.device != device:
		_input.device = device
		_arriving = true
	add_theme_stylebox_override(&"panel", taken_style if taken else open_style)
	# The white card's header is drawn in the key ramp: the card's material
	# swaps it for the seat's colour. The card's children keep their own.
	var colour := Party.colour(seat)
	material = SeatColours.material(colour)
	_colour_name.text = SeatColours.NAMES[colour]
	if taken and Party.host() == seat:
		_icon.texture = host_icon
	elif taken:
		_icon.texture = person_icon
	elif kept and not Party.is_cpu(seat):
		_icon.texture = null
	else:
		_icon.texture = cpu_icon
	var shown := taken or kept
	# The robot fills the open card; beside a doll, the icon is small.
	_icon.custom_minimum_size = Vector2(16, 16) if shown else Vector2(32, 32)
	_stage.visible = shown
	_stage.modulate = Color.WHITE if taken else FADED
	# Up and down pick a character only in a new party.
	_arrows.visible = taken and not kept
	_left.visible = taken
	_right.visible = taken
	_name.visible = shown
	if shown:
		var character := Cast.find(Party.character(seat))
		if _doll.character != character:
			_doll.character = character
		_doll.colour = colour
		_doll.play(&"idle_down")
		_name.text = character.display_name
	if kept and not taken and not Party.is_cpu(seat):
		_who.text = "Waiting"
	else:
		_who.text = PlayerInput.name_of(device)
	for label: Label in [_name, _colour_name, _who]:
		label.add_theme_color_override(&"font_color", INK if taken else CHALK)


# In a party carried on, the person's left and right move them to the next
# open seat, so each can find the seat they played.
func _move_seat() -> void:
	if _arriving:
		_arriving = _input.get_action_strength(&"move_left") > 0.0 \
				or _input.get_action_strength(&"move_right") > 0.0
		return
	var step := 0
	if _input.is_action_just_pressed(&"move_left"):
		step = -1
	elif _input.is_action_just_pressed(&"move_right"):
		step = 1
	if step != 0 and Party.move_seat(seat, step) != seat:
		_pick_sound.play()
		moved.emit()
