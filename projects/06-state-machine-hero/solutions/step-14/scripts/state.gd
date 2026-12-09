# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.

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
