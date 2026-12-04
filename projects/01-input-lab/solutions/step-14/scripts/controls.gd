# SPDX-License-Identifier: MIT
class_name ControlsScreen
extends Control
## Options > Controls: every action the player can bind again, with its keys
## and its controller button. Choose one, then press the new key or button.
## Any key or button can be bound, even Escape, so the way to cancel is to
## wait: after five seconds nothing changes. A new binding is saved at once.

signal closed

## How long the screen waits for a key or button, in seconds.
const WAIT_TIME := 5.0
## What the list calls each action.
const NAMES: Dictionary[StringName, String] = {
	&"move_up": "Up",
	&"move_down": "Down",
	&"move_left": "Left",
	&"move_right": "Right",
	&"interact": "Interact",
	&"pause": "Pause",
}

# Each action's two buttons in the list: its keys, then its controller button.
var _cells: Dictionary[StringName, Array] = {}
# The button whose binding is being changed, or null; its action; whether it
# waits for a controller button (true) or a key (false); and the time left.
var _waiting: Button = null
var _waiting_action: StringName = &""
var _waiting_pad := false
var _time_left := 0.0

@onready var _grid: GridContainer = $Panel/Scroll/Menu/Grid
@onready var _status: Label = $Panel/Scroll/Menu/Status
@onready var _back: Button = $Panel/Scroll/Menu/Back


func _ready() -> void:
	hide()
	set_process(false)
	# One row per action: its name, its keys, its controller button.
	for action in Settings.REMAPPABLE:
		var label := Label.new()
		label.text = NAMES[action]
		_grid.add_child(label)
		_cells[action] = [_add_cell(action, false), _add_cell(action, true)]
	_back.pressed.connect(close)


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


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


# Counts down while the screen waits for a key or button.
func _process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		_stop_waiting("Nothing changed.")
	else:
		_status.text = "Press a %s for %s. Cancels in %d." % [
				"button" if _waiting_pad else "key", NAMES[_waiting_action], ceili(_time_left)]


## Shows the screen with the current bindings and focuses the first one.
func open() -> void:
	_show_bindings()
	_status.text = "Choose a key or button to change it."
	show()
	(_cells[Settings.REMAPPABLE[0]][0] as Button).grab_focus()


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
	_grid.add_child(cell)
	return cell


func _start_waiting(cell: Button, action: StringName, pad: bool) -> void:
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
	Settings.rebind(action, event)
	Settings.save_settings()
	Prompts.bindings_changed()
	_stop_waiting("%s is now %s." % [NAMES[action], _binding_text(action, pad)])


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


# An action's keys, such as "Up, W", or its buttons, such as "D-pad up".
func _binding_text(action: StringName, pad: bool) -> String:
	var names := PackedStringArray()
	for event in Settings.bindings(action, pad):
		if pad:
			names.append(Prompts.button_name((event as InputEventJoypadButton).button_index))
		else:
			names.append(Prompts.key_label(event as InputEventKey))
	return ", ".join(names) if not names.is_empty() else "-"
