# SPDX-License-Identifier: MIT
extends GuardState
## Walks the guard's route: from point to point round the loop, waiting and
## looking round where a point says so. A guard with no route stands still.
## Seeing anyone at all makes the guard Suspicious. Back from a search, they
## go on from the route point they returned to.

## The route point the guard is walking to or waiting at.
var _point := 0
## Seconds left to wait at the point; 0 while walking.
var _wait := 0.0


func enter(previous: StringName) -> void:
	guard.alarmed = false
	guard.looking = false
	_wait = 0.0
	if previous == &"Return" and _has_route():
		_point = nearest_route_point()
	# Back to the point the guard was making for when something else came up.
	if _has_route():
		guard.go_to(_route_point().global_position)
	else:
		guard.stop()


func exit() -> void:
	guard.looking = false


func physics_update(delta: float) -> void:
	if guard.suspicion > 0.0:
		machine.transition_to(&"Suspicious")
		return
	if not _has_route():
		return
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_walk_on()
	elif guard.is_standing():
		var point := _route_point()
		if point.wait > 0.0:
			# Face the way the marker points, and wait there.
			guard.face(-point.global_basis.z)
			guard.looking = point.look_round
			_wait = point.wait
		else:
			_walk_on()


func _has_route() -> bool:
	return guard.route != null and guard.route.get_child_count() > 0


func _route_point() -> RoutePoint:
	return guard.route.get_child(_point) as RoutePoint


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	guard.looking = false
	_point = (_point + 1) % guard.route.get_child_count()
	guard.go_to(_route_point().global_position)
