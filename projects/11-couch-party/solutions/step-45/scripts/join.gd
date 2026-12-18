# SPDX-License-Identifier: MIT
extends Control
## The join screen: four seats, open until a person takes one. Each device
## presses its own Action to join, a controller by its number and the
## keyboard's two key sets by their keys, and takes the first open seat; its
## Pause leaves again. The first seat a person holds is the host's: the
## host's Action asks how many turns the party plays, the host's Left and
## Right choose, and Action again starts the party, with a CPU in every open
## seat. With nobody seated, Pause goes back to the title. The mouse has a
## button for each. A controller unplugged here simply leaves its seat.
##
## A party carried on, loaded by Continue, keeps its seats and its length:
## each person takes their seat again, and the host's Action starts it at
## once.

## The scene the party plays in.
@export_file("*.tscn") var party_scene := "res://scenes/park.tscn"
## The scene Back opens.
@export_file("*.tscn") var title_scene := "res://shell/title.tscn"
## Whether the host chooses how many turns the party plays before it starts.
## Free Play's join screen, for one minigame at a time, doesn't.
@export var choose_length := true

# True once the screen is on its way to another, so one press can't do two
# things.
var _done := false
# True while the host chooses how many turns the party plays.
var _choosing := false
# The length chosen, as an index into Party.LENGTHS.
var _length := 0
# The heading as the scene has it, shown again when the host stops choosing.
var _heading_text := ""

@onready var _seats: HBoxContainer = $Layout/Seats
@onready var _back: Button = $Layout/Top/Back
@onready var _start: Button = $Layout/Top/Start
@onready var _heading: Label = $Layout/Top/Heading
@onready var _lengths: HBoxContainer = $Layout/Lengths
@onready var _join_hint: PromptHint = $Layout/Hints/JoinHint
@onready var _leave_hint: PromptHint = $Layout/Hints/LeaveHint
@onready var _host_input: PlayerInput = $HostInput
@onready var _pick_sound: AudioStreamPlayer = $PickSound
@onready var _join_sound: AudioStreamPlayer = $JoinSound
@onready var _leave_sound: AudioStreamPlayer = $LeaveSound


func _ready() -> void:
	# Every seat opens, after Continue too: each person takes one here.
	Party.free_all_seats()
	_back.pressed.connect(go_back)
	_start.pressed.connect(start)
	for i in _lengths.get_child_count():
		(_lengths.get_child(i) as Button).pressed.connect(_pick_length.bind(i))
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_heading_text = "Take your seats" if Party.has_started() else _heading.text
	for card in _seats.get_children():
		(card as SeatCard).moved.connect(_show_seats)
	_show_seats()
	_show_lengths(false)


# While the host chooses the length, only the host's device counts: Left
# and Right move the choice, Action starts and Pause goes back to the seats.
# Its PlayerInput tells a stick pushed from a stick held.
func _physics_process(_delta: float) -> void:
	if not _choosing or _done:
		return
	if _host_input.is_action_just_pressed(&"move_left"):
		_pick_length(_length - 1)
	elif _host_input.is_action_just_pressed(&"move_right"):
		_pick_length(_length + 1)
	elif _host_input.is_action_just_pressed(&"action"):
		start()
	elif _host_input.is_action_just_pressed(&"pause"):
		_show_lengths(false)


func _unhandled_input(event: InputEvent) -> void:
	if _done or _choosing:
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
## A new party asks for its length first, unless the host is choosing it
## already; a party carried on keeps its own.
func start() -> void:
	if _done or Party.host() == -1:
		return
	if choose_length and not Party.has_started() and not _choosing:
		_show_lengths(true)
		return
	_done = true
	if _choosing:
		Party.set_turns(Party.LENGTHS[_length])
	Party.start()
	get_tree().change_scene_to_file(party_scene)


## Back to the title, or from choosing the length, back to the seats.
func go_back() -> void:
	if _done:
		return
	if _choosing:
		_show_lengths(false)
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


# A controller pulled out leaves its seat, as its Pause would. The host may
# have changed, so the host chooses the length again.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	var seat := Party.seat_of(device)
	if not connected and seat != -1:
		_show_lengths(false)
		Party.leave(seat)
		_leave_sound.play()
		_show_seats()


func _show_seats() -> void:
	for card in _seats.get_children():
		(card as SeatCard).show_seat()
	_start.disabled = Party.host() == -1


# Shows or hides the party's lengths. While they show, the seats keep still,
# the heading asks, and the hints say what Action and Pause do now.
func _show_lengths(shown: bool) -> void:
	_choosing = shown
	_lengths.visible = shown
	_seats.process_mode = Node.PROCESS_MODE_DISABLED if shown else Node.PROCESS_MODE_INHERIT
	_host_input.device = Party.device(Party.host()) if shown else PlayerInput.NOBODY
	_heading.text = "How many turns?" if shown else _heading_text
	_join_hint.text = "Start" if shown else "Join / Start"
	_leave_hint.text = "Back" if shown else "Leave"
	_pick_length(_length)


# Chooses one of the lengths, the first after the last and the last before
# the first, and lights its button.
func _pick_length(i: int) -> void:
	var count := Party.LENGTHS.size()
	if _choosing and posmod(i, count) != _length:
		_pick_sound.play()
	_length = posmod(i, count)
	for n in count:
		(_lengths.get_child(n) as Button).button_pressed = n == _length
