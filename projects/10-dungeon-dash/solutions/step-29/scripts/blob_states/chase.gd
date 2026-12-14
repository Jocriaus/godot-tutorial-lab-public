# SPDX-License-Identifier: MIT
extends BlobState
## Hops after the nearest hero along the navigation mesh, round whatever is
## in the way, and lunges once near. A hero who gets far enough away is lost.


func enter(_previous: StringName) -> void:
	blob.show_action(&"hop")


func physics_update(_delta: float) -> void:
	var hero := blob.nearest_hero()
	if hero == null or blob.distance_to(hero) > blob.give_up:
		machine.transition_to(&"Wander")
		return
	# Near enough: lunge, unless the last lunge is still being rested off.
	if blob.distance_to(hero) <= blob.lunge_range:
		machine.transition_to(&"Lunge")
	if machine.state == self:
		blob.go_to(hero.global_position, blob.chase_speed)
