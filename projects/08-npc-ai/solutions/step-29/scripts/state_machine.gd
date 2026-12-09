# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other. It keeps the rules: a
## state may only go to the states on its list.
##
## This is game 06's machine with only what the guards need: no parent
## states, no stack, no watchdog and no history.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## The state the machine starts in.
@export var initial_state: State

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0

# The states, by name.
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child in get_children():
		var child_state := child as State
		if child_state != null:
			child_state.machine = self
			_states[child_state.name] = child_state
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	state.physics_update(delta)


## Leaves the current state and enters the one named `target`, if the
## current state may go there. If not, it says so and stays.
func transition_to(target: StringName) -> void:
	if not target in state.goes_to:
		push_warning("%s %s: %s may not go to %s" % [owner.name, name, state.name, target])
		return
	_change(_states[target])


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	state.enter(previous)
	state_changed.emit(state.name)
