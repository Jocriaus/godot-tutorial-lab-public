# SPDX-License-Identifier: MIT
extends WardenState
## Heavy steps towards the nearest hero. Near enough, after a step or two,
## it makes the phase's next attack; one that keeps away is attacked anyway,
## from where it stands.

## The least time it walks between attacks, in seconds: a moment for the
## heroes to strike back.
const REST := 0.8
## The longest it walks before it attacks.
const LONGEST := 3.0


func enter(_previous: StringName) -> void:
	warden.show_action("walk")


func exit() -> void:
	warden.stop()


func physics_update(_delta: float) -> void:
	var hero := warden.nearest_hero()
	if hero == null:
		warden.stop()
		return
	warden.walk(warden.way_to(hero), warden.walk_speed)
	warden.keep_action("walk")
	var near := warden.distance_to(hero) < warden.reach
	if machine.time_in_state > REST and (near or machine.time_in_state > LONGEST):
		machine.transition_to(warden.next_attack())
