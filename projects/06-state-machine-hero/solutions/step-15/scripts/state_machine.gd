# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## It also keeps the rules: a state may only go to the states on its list,
## a state that outstays its time limit is sent to its fallback, and the
## last few states are kept, with their times, for the F3 overlay.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## How many states the history keeps, the current one included.
const HISTORY_SIZE := 8

## The state the machine starts in.
@export var initial_state: State
## States that any state may go to, on top of each state's own list: the
## hero can be hurt whatever it is doing.
@export var from_anywhere: Array[StringName] = []

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0
## The last states, oldest first, each as {"name": ..., "time": seconds};
## the last one is the current state.
var history: Array[Dictionary] = []


func _ready() -> void:
	# The overlay finds every machine through this group, not a node path.
	add_to_group(&"state_machines")
	for child in get_children():
		(child as State).machine = self
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## A name for warnings and the overlay, such as "Hero Machine".
func title() -> String:
	return "%s %s" % [owner.name, name]


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	history[-1]["time"] = time_in_state
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send the state to its fallback, whatever its list says.
	if state.time_limit > 0.0 and time_in_state > state.time_limit:
		push_warning("%s: %s lasted over its limit of %.2f s; going to %s" % [
				title(), state.name, state.time_limit, state.fallback])
		_change(get_node(NodePath(state.fallback)) as State)
		return
	var current := state
	current.handle_input()
	if state == current:
		current.physics_update(delta)


## Leaves the current state and enters the one named `target`, if the
## current state may go there and `target` is ready to be entered.
func transition_to(target: StringName) -> void:
	if target not in state.goes_to and target not in from_anywhere:
		push_warning("%s: %s may not go to %s" % [title(), state.name, target])
		return
	var next := get_node(NodePath(target)) as State
	if next.can_enter():
		_change(next)


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	history.append({"name": state.name, "time": 0.0})
	if history.size() > HISTORY_SIZE:
		history.pop_front()
	state.enter(previous)
	state_changed.emit(state.name)
