# SPDX-License-Identifier: MIT
extends ArcherState
## Stands and watches the nearest hero. Too near, and it backs away; in
## reach and in sight, and it aims.


func enter(_previous: StringName) -> void:
	archer.stop()
	archer.show_action("idle")


func physics_update(_delta: float) -> void:
	var hero := archer.nearest_hero()
	if hero == null:
		return
	archer.face(archer.way_to(hero))
	var distance := archer.distance_to(hero)
	# Each of these may say no, while its Cooldown runs: then the archer
	# stays and watches.
	if distance < archer.keep_away:
		machine.transition_to(&"Retreat")
	if machine.state == self and distance <= archer.reach and archer.can_see(hero):
		machine.transition_to(&"Aim")
