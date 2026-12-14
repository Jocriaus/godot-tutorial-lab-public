# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## It also keeps the rules: a state may only go to the states on its list,
## or to those any state may go to, and a state that outstays its time limit
## is sent to its fallback.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## The state the machine starts in.
@export var initial_state: State
## States that any state may go to, on top of each state's own list: the
## hero can be hurt whatever they are doing.
@export var from_anywhere: Array[StringName] = []

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0

var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child in get_children():
		var found := child as State
		if found != null:
			found.machine = self
			_states[found.name] = found
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send it to its fallback, whatever its list says.
	if state.time_limit > 0.0 and time_in_state > state.time_limit:
		push_warning("%s %s: %s lasted over its limit of %.2f s; going to %s" % [
				owner.name, name, state.name, state.time_limit, state.fallback])
		_change(_states[state.fallback])
		return
	var current := state
	state.handle_input()
	if state == current:
		state.physics_update(delta)


## Leaves the current state and enters the one named `target`, if the
## current state may go there and `target` is ready to be entered.
func transition_to(target: StringName) -> void:
	if not (target in from_anywhere or target in state.goes_to):
		push_warning("%s %s: %s may not go to %s" % [owner.name, name, state.name, target])
		return
	var next := _states[target]
	if next.can_enter():
		_change(next)


## Leaves the current state and enters it again: a new stay, which the
## watchdog counts from the start, with the state's own name as `previous`.
func restart() -> void:
	_change(state)


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	state.enter(previous)
	state_changed.emit(state.name)
