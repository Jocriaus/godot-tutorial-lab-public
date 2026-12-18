# SPDX-License-Identifier: MIT
class_name MissingController
extends CanvasLayer
## Pauses the party when a seated player's controller is unplugged, and says
## whose seat it was. There are three ways on: plug the controller back in;
## press Action on a controller or key set that holds no seat, to take the
## seat over; or let a CPU play it. Two missing at once are dealt with in
## turn.

# The seats whose controller is missing, the first to go first.
var _missing: Array[int] = []
# The controller each missing seat had, by seat, to know it when it's back.
var _lost: Dictionary[int, int] = {}
# Whether something else, such as the pause menu, had paused the game when
# the first controller went: it's left that way afterwards.
var _was_paused := false

@onready var _message: Label = $Dim/Panel/Lines/Message
@onready var _cpu: Button = $Dim/Panel/Lines/Cpu


func _ready() -> void:
	hide()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_cpu.pressed.connect(_take_first.bind(PlayerInput.NOBODY))


## True while a seat waits for its controller.
func is_waiting() -> bool:
	return not _missing.is_empty()


func _input(event: InputEvent) -> void:
	if not is_waiting():
		return
	var player_device := PlayerInput.pressed_by(event, &"action")
	if player_device != PlayerInput.NOBODY and Party.seat_of(player_device) == -1:
		_take_first(player_device)
		get_viewport().set_input_as_handled()
	# The pause menu may be open underneath: its Pause and Back would set the
	# game running while a seat still waits.
	elif event.is_action_pressed(&"pause") or event.is_action_pressed(&"b_pause") \
			or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()


func _on_joy_connection_changed(player_device: int, connected: bool) -> void:
	if connected:
		# Plugged back in: Godot gives a controller the lowest free number,
		# so the one pulled out comes back with its own.
		for n in _lost:
			if _lost[n] == player_device:
				_take(n, player_device)
				return
		return
	var n := Party.seat_of(player_device)
	if n == -1 or _missing.has(n):
		return
	if not is_waiting():
		_was_paused = get_tree().paused
	_missing.append(n)
	_lost[n] = player_device
	get_tree().paused = true
	_show_first()


# Gives the first waiting seat to a device, or to a CPU.
func _take_first(player_device: int) -> void:
	_take(_missing[0], player_device)


func _take(n: int, player_device: int) -> void:
	_missing.erase(n)
	_lost.erase(n)
	Party.hand_over(n, player_device)
	if is_waiting():
		_show_first()
	else:
		hide()
		get_tree().paused = _was_paused


func _show_first() -> void:
	var n := _missing[0]
	_message.text = "Player %d: %s" % [n + 1, PlayerInput.name_of(_lost[n])]
	show()
	_cpu.grab_focus()
