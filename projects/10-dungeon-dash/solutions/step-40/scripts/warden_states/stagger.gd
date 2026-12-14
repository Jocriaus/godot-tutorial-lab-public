# SPDX-License-Identifier: MIT
extends WardenState
## Spent by its slam: it sinks down and holds there, open to hits, which do
## double. Then it gets up and walks on.

## How long it stays down, in seconds.
const TIME := 2.0

var _sink := 0.0
var _held := false


func enter(_previous: StringName) -> void:
	warden.stop()
	warden.staggered = true
	_sink = warden.show_action("stagger")
	_held = false


func exit() -> void:
	warden.staggered = false


func physics_update(_delta: float) -> void:
	if not _held and machine.time_in_state >= _sink:
		_held = true
		warden.show_action("stagger_hold")
	if machine.time_in_state >= TIME:
		machine.transition_to(&"Walk")
