# SPDX-License-Identifier: MIT
extends GuardState
## The guard is sure: they run at whoever they saw, finding a new path to
## them four times a second. Close enough, they catch them. Out of sight for
## a second, they have lost them, and turn Suspicious again.

## How often the guard finds a new path, in seconds.
const REPATH_TIME := 0.25

## How near the guard must get to catch someone, in metres.
@export var catch_distance := 1.0
## How long the guard may go without seeing them before they are lost, in
## seconds.
@export var lose_time := 1.0

var _unseen := 0.0
var _repath := 0.0


func enter(_previous: StringName) -> void:
	guard.alarmed = true
	_unseen = 0.0
	_repath = 0.0


func physics_update(delta: float) -> void:
	if guard.seen != null:
		_unseen = 0.0
		var to_seen := guard.seen.global_position - guard.global_position
		to_seen.y = 0.0
		if to_seen.length() <= catch_distance:
			machine.transition_to(&"Caught")
			return
	else:
		_unseen += delta
		if _unseen >= lose_time:
			machine.transition_to(&"Suspicious")
			return
	_repath -= delta
	if _repath <= 0.0:
		_repath = REPATH_TIME
		guard.go_to(guard.last_seen, guard.run_speed)
