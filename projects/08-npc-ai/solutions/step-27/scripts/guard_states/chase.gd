# SPDX-License-Identifier: MIT
extends GuardState
## The guard is sure: they run at whoever they saw. Four times a second they
## look again at where that is, and find a new path there only if it has
## moved a metre or more from where their path leads, or if they have got
## to the end of the path without them. Close enough, they catch them.
## Out of sight for a second, they have lost them, and Search.

## How often the guard looks at whether to find a new path, in seconds.
const REPATH_TIME := 0.25
## How far the one they chase must move from the end of the guard's path
## before the guard finds a new one, in metres.
const REPATH_DISTANCE := 1.0

## How near the guard must get to catch someone, in metres.
@export var catch_distance := 1.0
## How long the guard may go without seeing them before they are lost, in
## seconds.
@export var lose_time := 1.0

var _unseen := 0.0
var _repath := 0.0
# Where the guard's path leads.
var _path_to := Vector3.INF


func enter(_previous: StringName) -> void:
	guard.alarmed = true
	_unseen = 0.0
	_repath = 0.0
	_path_to = Vector3.INF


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
			machine.transition_to(&"Search")
			return
	_repath -= delta
	if _repath <= 0.0:
		_repath = REPATH_TIME
		# A new path if they have moved a metre from where it leads, or if
		# the guard has got there and they are somewhere else.
		var moved := guard.last_seen.distance_to(_path_to) >= REPATH_DISTANCE
		if moved or (guard.is_standing() and guard.last_seen != _path_to):
			_path_to = guard.last_seen
			guard.go_to(_path_to, guard.run_speed)
