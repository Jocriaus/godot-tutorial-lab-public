# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.
##
## A state can also be a parent state, with states as its children. Its
## handle_input() and physics_update() then run after the current child's,
## and its rules count for each child. The machine never enters a parent
## state itself, so a parent's enter() and exit() aren't called.

## The states this one may go to, by node name, on top of those its parent
## states may go to. The machine refuses a change to any other, with a
## warning.
@export var goes_to: Array[StringName] = []
## The longest this state may last, in seconds, or 0 for no limit of its
## own (its parent's then counts). Set it a little above the time the state
## takes to end by itself, and the machine's watchdog catches a state that
## never ends.
@export var time_limit := 0.0
## Where the watchdog sends this state when it outstays its time limit.
@export var fallback: StringName

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Asked before the machine enters this state. A state that isn't ready,
## such as a dash still cooling down, returns false, and the machine stays
## where it is.
func can_enter() -> bool:
	return true


## Called when the machine enters this state. `previous` is the name of the
## state it left, or empty when the machine starts.
func enter(_previous: StringName) -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called once each physics frame, before physics_update(), to read the
## buttons. If it changes the state, physics_update() waits for the new
## state's turn next frame.
func handle_input() -> void:
	pass


## Called once each physics frame: moves, counts down, and changes state
## when the world says so, such as on landing.
func physics_update(_delta: float) -> void:
	pass
