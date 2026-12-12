# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## A state can be the child of another, its parent state. The current state
## is always one without children of its own; its parents run after it,
## sharing what their children have in common, and lend it their rules.
##
## It also keeps the rules: a state may only go to the states on its list,
## a state that outstays its time limit is sent to its fallback, and the
## last few states are kept, with their times, for the F3 overlay.
##
## And it can remember: push_state() goes to a state but keeps the one it
## left on a stack, and pop_state() goes back to it.
##
## Its record keeps each state's longest stay and counts the watchdog's
## catches, for the bot that checks no state can get stuck.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## How many states the history keeps, the current one included.
const HISTORY_SIZE := 8
## The deepest the stack may go, the current state included. A stack that
## keeps growing is a bug, as a state that never ends is.
const MAX_DEPTH := 3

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
## The states push_state() left, waiting to be gone back to, oldest first.
var stack: Array[State] = []
## Each state's longest stay and limit, and the watchdog's catches.
var record := StateRecord.new("")

# Every state below the machine, at any depth, by name.
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	# The overlay finds every machine through this group, not a node path.
	add_to_group(&"state_machines")
	# The bot finds every record, whatever kind of machine keeps it,
	# through this one.
	add_to_group(&"recorded")
	record.title = title()
	for child in get_children():
		_gather(child as State)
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
	record.note(state.name, time_in_state, limit_of(state))
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send the state to its fallback, whatever its list says. A state with
	# no limit of its own has its parent's. A pushed state with no fallback
	# goes back to the state below it.
	for layer in layers(state):
		if layer.time_limit > 0.0:
			if time_in_state > layer.time_limit:
				var back := layer.fallback == &"" and not stack.is_empty()
				push_warning("%s: %s lasted over its limit of %.2f s; going to %s" % [
						title(), state.name, layer.time_limit,
						stack.back().name if back else layer.fallback])
				record.catch(state.name)
				if back:
					pop_state()
				else:
					_change(_states[layer.fallback])
				return
			break
	# The state has the first say, then its parents: once any of them
	# changes the state, the rest wait for next frame.
	var current := state
	for layer in layers(current):
		layer.handle_input()
		if state != current:
			return
	for layer in layers(current):
		layer.physics_update(delta)
		if state != current:
			return


## Leaves the current state and enters the one named `target`, if the
## current state or one of its parents may go there, and `target` is ready
## to be entered.
func transition_to(target: StringName) -> void:
	if not _may_go(target):
		return
	var next := _states[target]
	if next.can_enter():
		_change(next)


## Leaves the current state and enters it again: a new stay, which the
## watchdog counts from the start.
func restart() -> void:
	_change(state)


## Goes to the state named `target`, as transition_to() does, but puts the
## state it leaves on the stack, so pop_state() can go back to it.
func push_state(target: StringName) -> void:
	if not _may_go(target):
		return
	if stack.size() + 1 >= MAX_DEPTH:
		push_warning("%s: the stack is full; %s isn't pushed on %s" % [title(), target, state.name])
		return
	var next := _states[target]
	if next.can_enter():
		stack.append(state)
		_change(next)


## Leaves the current state and goes back to the last one push_state() left.
## That state is entered again, with the state it comes back from as
## `previous`.
func pop_state() -> void:
	if stack.is_empty():
		push_warning("%s: %s has nothing below it to go back to" % [title(), state.name])
		return
	_change(stack.pop_back())


# Whether the current state, or one of its parents, may go to `target`. If
# not, it says so.
func _may_go(target: StringName) -> bool:
	var allowed := target in from_anywhere
	for layer in layers(state):
		allowed = allowed or target in layer.goes_to
	if not allowed:
		push_warning("%s: %s may not go to %s" % [title(), state.name, target])
	return allowed


## How long `of` may last, in seconds: its own limit, or else its nearest
## parent's; 0 if none of them has one.
func limit_of(of: State) -> float:
	for layer in layers(of):
		if layer.time_limit > 0.0:
			return layer.time_limit
	return 0.0


## A state and its parent states, the state first.
func layers(of: State) -> Array[State]:
	var chain: Array[State] = []
	var node: Node = of
	while node is State:
		chain.append(node as State)
		node = node.get_parent()
	return chain


func _gather(found: State) -> void:
	found.machine = self
	_states[found.name] = found
	# Its children, if it is a parent state. Other nodes below a state,
	# such as a timer, aren't states.
	for child in found.get_children():
		if child is State:
			_gather(child as State)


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
