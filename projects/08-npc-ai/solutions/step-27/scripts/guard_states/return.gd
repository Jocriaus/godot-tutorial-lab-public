# SPDX-License-Identifier: MIT
extends GuardState
## The guard gives up the search, forgets, and walks back to the nearest
## point of their route, to patrol again from there. Seeing or hearing
## anyone on the way makes them Suspicious.


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.forget()
	var index := nearest_route_point()
	if index >= 0:
		guard.go_to((guard.route.get_child(index) as Node3D).global_position)
	else:
		guard.stop()


func physics_update(_delta: float) -> void:
	if guard.seen != null or guard.heard:
		machine.transition_to(&"Suspicious")
		return
	if guard.is_standing():
		machine.transition_to(&"Patrol")
