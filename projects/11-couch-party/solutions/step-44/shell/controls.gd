# SPDX-License-Identifier: MIT
class_name ControlsScreen
extends Control
## Options > Controls: every action the player can bind again, with its keys
## and its controller button. Choose one, then press the new key or button.
## Any key or button can be bound, even Escape, so the way to cancel is to
## wait: after five seconds nothing changes. A key or button another action
## already uses asks first whether to swap the two. Reset to defaults puts
## back the project's bindings. Every change is saved at once.
##
## The question is a panel on this screen rather than a separate window, so
## the keyboard, the controller and the mouse all answer it the same way.

signal closed

## How long the screen waits for a key or button, in seconds.
const WAIT_TIME := 5.0

# Each action's two buttons in the list: its keys, then its controller button.
var _cells: Dictionary[StringName, Array] = {}
# The button whose binding is being changed, or null; its action; whether it
# waits for a controller button (true) or a key (false); and the time left.
var _waiting: Button = null
var _waiting_action: StringName = &""
var _waiting_pad := false
var _time_left := 0.0
# The binding the swap question is about: the action, the key or button, and
# the other action that uses it now.
var _swap_action: StringName = &""
var _swap_event: InputEvent = null
var _swap_other: StringName = &""
# The binding the player was on last: where the screen opens next time.
var _last_cell: Button = null

@onready var _pad: Label = $Panel/Scroll/Menu/Pad
@onready var _grid: GridContainer = $Panel/Scroll/Menu/Grid
@onready var _status: Label = $Panel/Scroll/Menu/Status
@onready var _reset: Button = $Panel/Scroll/Menu/Buttons/Reset
@onready var _back: Button = $Panel/Scroll/Menu/Buttons/Back
@onready var _clash: Control = $Clash
@onready var _question: Label = $Clash/Box/Ask/Question
@onready var _swap: Button = $Clash/Box/Ask/Answers/Swap
@onready var _cancel: Button = $Clash/Box/Ask/Answers/Cancel


func _ready() -> void:
	hide()
	set_process(false)
	# One row per action: its name, its keys, its controller button.
	for action in Settings.REMAPPABLE:
		var label := Label.new()
		label.text = Settings.REMAPPABLE[action]
		_grid.add_child(label)
		_cells[action] = [_add_cell(action, false), _add_cell(action, true)]
	_link_grid()
	_reset.pressed.connect(_on_reset_pressed)
	# Which controller the player has: it may change while the screen shows.
	Prompts.pad_changed.connect(_show_pad)
	_back.pressed.connect(close)
	_swap.pressed.connect(_on_swap_confirmed)
	_cancel.pressed.connect(_on_swap_canceled)
	# While the question shows, the focus stays on its two buttons: up and
	# down go nowhere; left, right, Tab and Shift+Tab go between them.
	for answer: Button in [_swap, _cancel]:
		var other := _cancel if answer == _swap else _swap
		answer.focus_neighbor_top = ^"."
		answer.focus_neighbor_bottom = ^"."
		answer.focus_neighbor_left = answer.get_path_to(other)
		answer.focus_neighbor_right = answer.get_path_to(other)
		answer.focus_next = answer.get_path_to(other)
		answer.focus_previous = answer.get_path_to(other)


# While the screen waits, every input comes here first and goes no further,
# so no menu reacts to the key or button being bound.
func _input(event: InputEvent) -> void:
	if _waiting == null:
		return
	get_viewport().set_input_as_handled()
	if not event.is_pressed() or event.is_echo():
		return
	if (_waiting_pad and event is InputEventJoypadButton) or (not _waiting_pad and event is InputEventKey):
		_bind(event)


# Back closes the screen, or answers Cancel while the question shows.
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		if _clash.visible:
			_on_swap_canceled()
		else:
			close()
		get_viewport().set_input_as_handled()


# Counts down while the screen waits for a key or button.
func _process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		_stop_waiting("Nothing changed.")
	else:
		_status.text = "Press a %s for %s. Cancels in %d." % [
				"button" if _waiting_pad else "key", Settings.REMAPPABLE[_waiting_action], ceili(_time_left)]


## Shows the screen with the current bindings and focuses the one the
## player was on last, or the first.
func open() -> void:
	_show_bindings()
	_show_pad()
	_status.text = "Choose a key or button to change it."
	_clash.hide()
	show()
	# The binding the player was on last, else the first action's keys, or
	# Reset to defaults while the game has no actions listed yet.
	if _last_cell != null:
		_last_cell.grab_focus()
	elif Settings.REMAPPABLE.is_empty():
		_reset.grab_focus()
	else:
		(_cells[Settings.REMAPPABLE.keys()[0]][0] as Button).grab_focus()


func _show_pad() -> void:
	_pad.text = "Controller used last: %s" % Prompts.pad_text()


## Hides the screen.
func close() -> void:
	_stop_waiting("")
	hide()
	closed.emit()


func _add_cell(action: StringName, pad: bool) -> Button:
	var cell := Button.new()
	# The keys column takes the room the other two leave. A long key name is
	# cut short there rather than pushing the list off the screen.
	if not pad:
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.clip_text = true
		cell.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	cell.pressed.connect(_start_waiting.bind(cell, action, pad))
	cell.focus_entered.connect(_on_cell_focused.bind(cell))
	_grid.add_child(cell)
	return cell


# Up and down go along a column, left and right across a row, and every edge
# wraps round: off the top or the bottom of the keys column to Reset, of the
# controller column to Back, so no direction is ever a dead end, and none
# lets the focus wander out of the screen.
func _link_grid() -> void:
	var rows: Array = _cells.values()
	var bottom: Array[Button] = [_reset, _back]
	for row in rows.size():
		for column in 2:
			var cell: Button = rows[row][column]
			var other: Button = rows[row][1 - column]
			var above: Control = rows[row - 1][column] if row > 0 else bottom[column]
			var below: Control = rows[row + 1][column] if row < rows.size() - 1 else bottom[column]
			cell.focus_neighbor_top = cell.get_path_to(above)
			cell.focus_neighbor_bottom = cell.get_path_to(below)
			cell.focus_neighbor_left = cell.get_path_to(other)
			cell.focus_neighbor_right = cell.get_path_to(other)
	for column in 2:
		var button := bottom[column]
		var other := bottom[1 - column]
		button.focus_neighbor_left = button.get_path_to(other)
		button.focus_neighbor_right = button.get_path_to(other)
		if not rows.is_empty():
			button.focus_neighbor_top = button.get_path_to(rows[-1][column])
			button.focus_neighbor_bottom = button.get_path_to(rows[0][column])


func _on_cell_focused(cell: Button) -> void:
	_last_cell = cell


func _start_waiting(cell: Button, action: StringName, pad: bool) -> void:
	# An action the project binds to no controller, such as a second key
	# set's, takes keys only.
	if pad and not Settings.uses_pad(action):
		_status.text = "%s takes keys only." % Settings.REMAPPABLE[action]
		return
	_waiting = cell
	_waiting_action = action
	_waiting_pad = pad
	_time_left = WAIT_TIME
	cell.text = "..."
	set_process(true)
	_process(0.0)


func _bind(event: InputEvent) -> void:
	var action := _waiting_action
	var pad := _waiting_pad
	var other := Settings.action_using(event, action)
	if other != &"":
		# Ask first. The focus goes to Swap, so a controller can answer too.
		_stop_waiting("%s is already bound to %s." % [_event_text(event), Settings.REMAPPABLE[other]])
		_swap_action = action
		_swap_event = event
		_swap_other = other
		_question.text = "%s is already bound to %s. Swap the two?" % [_event_text(event), Settings.REMAPPABLE[other]]
		_clash.show()
		_swap.grab_focus()
		return
	Settings.rebind(action, event)
	_save()
	_stop_waiting("%s is now %s." % [Settings.REMAPPABLE[action], _binding_text(action, pad)])


func _on_swap_confirmed() -> void:
	_clash.hide()
	var pad := _swap_event is InputEventJoypadButton
	Settings.swap(_swap_action, _swap_other, _swap_event)
	_save()
	_show_bindings()
	_status.text = "%s is now %s, and %s is %s." % [Settings.REMAPPABLE[_swap_action], _binding_text(_swap_action, pad),
			Settings.REMAPPABLE[_swap_other], _binding_text(_swap_other, pad)]
	_refocus()


func _on_swap_canceled() -> void:
	_clash.hide()
	_status.text = "Nothing changed."
	_refocus()


func _on_reset_pressed() -> void:
	Settings.reset_bindings()
	_save()
	_show_bindings()
	_status.text = "Every binding is back to its default."


# Saves the bindings and tells the prompts.
func _save() -> void:
	Settings.save_settings()
	Prompts.bindings_changed()


# After the swap question, the focus goes back to the binding it was about.
func _refocus() -> void:
	(_cells[_swap_action][1 if _swap_event is InputEventJoypadButton else 0] as Button).grab_focus()


func _stop_waiting(message: String) -> void:
	_waiting = null
	set_process(false)
	_show_bindings()
	if message != "":
		_status.text = message


func _show_bindings() -> void:
	for action in Settings.REMAPPABLE:
		(_cells[action][0] as Button).text = _binding_text(action, false)
		(_cells[action][1] as Button).text = _binding_text(action, true)


# A key's or a controller button's name.
func _event_text(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		return Prompts.button_name((event as InputEventJoypadButton).button_index)
	return Prompts.key_label(event as InputEventKey)


# An action's keys, such as "Up, W", or its buttons, such as "D-pad up".
func _binding_text(action: StringName, pad: bool) -> String:
	var names := PackedStringArray()
	for event in Settings.bindings(action, pad):
		names.append(_event_text(event))
	return ", ".join(names) if not names.is_empty() else "-"
