# SPDX-License-Identifier: MIT
extends Control
## The join screen: four seats, open until a person takes one. Each device
## presses its own Action to join, a controller by its number and the
## keyboard's two key sets by their keys, and takes the first open seat; its
## Pause leaves again. The first seat a person holds is the host's: the
## host's Action starts the party, with a CPU in every open seat. With nobody
## seated, Pause goes back to the title. The mouse has a button for each.
## A controller unplugged here simply leaves its seat.

## The scene the party plays in.
@export_file("*.tscn") var party_scene := "res://scenes/park.tscn"
## The scene Back opens.
@export_file("*.tscn") var title_scene := "res://shell/title.tscn"

# True once the screen is on its way to another, so one press can't do two
# things.
var _done := false

@onready var _seats: HBoxContainer = $Layout/Seats
@onready var _back: Button = $Layout/Top/Back
@onready var _start: Button = $Layout/Top/Start
@onready var _join_sound: AudioStreamPlayer = $JoinSound
@onready var _leave_sound: AudioStreamPlayer = $LeaveSound


func _ready() -> void:
	# Every seat opens, after Continue too: each person takes one here.
	Party.free_all_seats()
	_back.pressed.connect(go_back)
	_start.pressed.connect(start)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_show_seats()


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	var by := PlayerInput.pressed_by(event, &"action")
	if by != PlayerInput.NOBODY:
		get_viewport().set_input_as_handled()
		_on_action(by)
		return
	by = PlayerInput.pressed_by(event, &"pause")
	if by != PlayerInput.NOBODY:
		get_viewport().set_input_as_handled()
		_on_pause(by)


## Starts the party: a CPU plays every open seat. It needs a person seated.
func start() -> void:
	if _done or Party.host() == -1:
		return
	_done = true
	Party.start()
	get_tree().change_scene_to_file(party_scene)


## Back to the title.
func go_back() -> void:
	if _done:
		return
	_done = true
	get_tree().change_scene_to_file(title_scene)


# A device's Action: a device with no seat takes the first open one; the
# host's starts the party.
func _on_action(device: int) -> void:
	var seat := Party.seat_of(device)
	if seat == -1:
		if Party.join(device) != -1:
			_join_sound.play()
			_show_seats()
	elif seat == Party.host():
		start()


# A device's Pause: a seated device leaves its seat; with nobody seated, the
# screen goes back to the title.
func _on_pause(device: int) -> void:
	var seat := Party.seat_of(device)
	if seat != -1:
		Party.leave(seat)
		_leave_sound.play()
		_show_seats()
	elif Party.host() == -1:
		go_back()


# A controller pulled out leaves its seat, as its Pause would.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	var seat := Party.seat_of(device)
	if not connected and seat != -1:
		Party.leave(seat)
		_leave_sound.play()
		_show_seats()


func _show_seats() -> void:
	for card in _seats.get_children():
		(card as SeatCard).show_seat()
	_start.disabled = Party.host() == -1
