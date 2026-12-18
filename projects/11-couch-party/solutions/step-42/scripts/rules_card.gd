# SPDX-License-Identifier: MIT
class_name RulesCard
extends CanvasLayer
## The card before a minigame: its name, its kind and its rules, then what
## the action button does and each seat's own button for it. Each person
## presses their button when they are ready, and a tick shows; a CPU is
## ready at once. When every seat is ready the card closes and says so.

## Every seat is ready: the minigame can count down.
signal all_ready

## How long the card stays when nobody needs to press, in seconds: a party
## of CPUs alone still shows each minigame's rules for a moment.
const CPU_WAIT := 1.5
## How long the card stays once the last person is ready, so their tick
## shows.
const READY_PAUSE := 0.4

# Whether each seat is ready, by seat.
var _ready_seats: Array[bool] = []

@onready var _name: Label = $Dim/Center/Card/Lines/Name
@onready var _kind: Label = $Dim/Center/Card/Lines/Kind
@onready var _rules: Label = $Dim/Center/Card/Lines/Rules
@onready var _action: Label = $Dim/Center/Card/Lines/Action
@onready var _seats: GridContainer = $Dim/Center/Card/Lines/Seats
@onready var _close_timer: Timer = $CloseTimer
@onready var _ready_sound: AudioStreamPlayer = $ReadySound


func _ready() -> void:
	hide()
	_close_timer.timeout.connect(_close)
	Party.device_changed.connect(_on_device_changed)


## Shows the card for a minigame, every person not ready yet. In a 1 vs 3
## with controls of its own for the seat playing alone, solo, the action
## line names both: "P1 Fire, the rest Shove:". In a 2 vs 2 the kind line
## names the teams, each seat's team by seat: "2 vs 2: P1 and P4 vs P2 and
## P3".
func open(data: MinigameData, solo := -1, teams: Array[int] = []) -> void:
	_name.text = data.display_name
	_kind.text = data.kind_name()
	if not teams.is_empty():
		var sides: Array[String] = []
		for team in 2:
			var names: Array[String] = []
			for n in teams.size():
				if teams[n] == team:
					names.append("P%d" % (n + 1))
			sides.append(" and ".join(names))
		_kind.text += ": %s vs %s" % sides
	_rules.text = data.rules
	_action.text = data.action + ":"
	if solo >= 0 and data.solo_action != "":
		_action.text = "P%d %s, the rest %s:" % [solo + 1, data.solo_action, data.action]
	_ready_seats.clear()
	for n in Party.SEATS:
		_ready_seats.append(Party.device(n) == PlayerInput.NOBODY)
		_show_seat(n)
	show()
	if not _ready_seats.has(false):
		_close_timer.start(CPU_WAIT)


## Whether seat n is ready.
func is_seat_ready(n: int) -> bool:
	return _ready_seats[n]


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var by := PlayerInput.pressed_by(event, &"action")
	var n := Party.seat_of(by)
	if by == PlayerInput.NOBODY or n == -1 or _ready_seats[n]:
		return
	get_viewport().set_input_as_handled()
	_ready_seats[n] = true
	_ready_sound.play()
	_show_seat(n)
	if not _ready_seats.has(false):
		_close_timer.start(READY_PAUSE)


# A seat's row: its number, then its person's button or the robot, then a
# tick once it is ready.
func _show_seat(n: int) -> void:
	var row := _seats.get_child(n)
	var device := Party.device(n)
	var button := row.get_node("Button") as PromptHint
	button.visible = device != PlayerInput.NOBODY
	if button.visible:
		button.device = device
	(row.get_node("Cpu") as Control).visible = device == PlayerInput.NOBODY
	(row.get_node("Ready") as Control).visible = _ready_seats[n]


# A seat handed to a CPU is ready; one taken over by a person waits for them.
func _on_device_changed(n: int) -> void:
	if not visible:
		return
	_ready_seats[n] = Party.device(n) == PlayerInput.NOBODY
	_show_seat(n)
	if not _ready_seats.has(false):
		_close()


func _close() -> void:
	if not visible:
		return
	hide()
	all_ready.emit()
