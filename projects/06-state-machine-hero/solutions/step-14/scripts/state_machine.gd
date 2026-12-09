# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## The state the machine starts in.
@export var initial_state: State

## The current state.
var state: State


func _ready() -> void:
	for child in get_children():
		(child as State).machine = self
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	state = initial_state
	state.enter(&"")
	state_changed.emit(state.name)


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	var current := state
	current.handle_input()
	if state == current:
		current.physics_update(delta)


## Leaves the current state and enters the one named `target`, if that
## state is ready to be entered.
func transition_to(target: StringName) -> void:
	var next := get_node(NodePath(target)) as State
	if not next.can_enter():
		return
	var previous := state.name
	state.exit()
	state = next
	state.enter(previous)
	state_changed.emit(state.name)
