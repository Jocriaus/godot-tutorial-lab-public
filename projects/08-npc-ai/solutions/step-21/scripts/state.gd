# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.

## The states this one may go to, by node name. The machine refuses a change
## to any other, with a warning.
@export var goes_to: Array[StringName] = []

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Called when the machine enters this state. `previous` is the name of the
## state it left, or empty when the machine starts.
func enter(_previous: StringName) -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called once each physics frame while this is the current state: moves,
## counts down, and changes state when the world says so.
func physics_update(_delta: float) -> void:
	pass
