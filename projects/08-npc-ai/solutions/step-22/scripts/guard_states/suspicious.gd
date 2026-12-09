# SPDX-License-Identifier: MIT
extends GuardState
## The guard noticed something: they stop and turn to look, then creep to
## where they last saw it. A full meter starts a Chase; once the meter is
## empty they forget it and go back to their Patrol.

## How long the guard stands and looks before creeping closer, in seconds.
@export var look_time := 1.0

# Where the guard is creeping to.
var _target := Vector3.INF


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.stop()
	guard.face(guard.last_seen - guard.global_position)
	_target = Vector3.INF


func physics_update(_delta: float) -> void:
	if guard.suspicion >= 1.0:
		machine.transition_to(&"Chase")
		return
	if guard.suspicion <= 0.0:
		machine.transition_to(&"Patrol")
		return
	if machine.time_in_state < look_time:
		# Still looking: keep facing whoever they can see.
		if guard.seen != null:
			guard.face(guard.last_seen - guard.global_position)
	elif _target.distance_to(guard.last_seen) > 0.5:
		# Creep to where they saw them last, and on again if that moves.
		_target = guard.last_seen
		guard.go_to(_target, guard.creep_speed)
