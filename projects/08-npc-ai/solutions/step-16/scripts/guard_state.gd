# SPDX-License-Identifier: MIT
class_name GuardState
extends State
## A state of a guard: a State that knows the guard's body, its owner.

@onready var guard := owner as Guard


## The number of the guard's route point nearest them, as the crow flies, or
## -1 if they have no route.
func nearest_route_point() -> int:
	if guard.route == null:
		return -1
	var nearest := -1
	var best := INF
	for i in guard.route.get_child_count():
		var point := guard.route.get_child(i) as Node3D
		var distance := point.global_position.distance_to(guard.global_position)
		if distance < best:
			best = distance
			nearest = i
	return nearest
