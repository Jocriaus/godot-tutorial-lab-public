# SPDX-License-Identifier: MIT
class_name Hitbox
extends Area3D
## A blow's reach. strike() hurts every Hurtbox inside the area at that
## moment, once. Its Collision Mask says whose hurtboxes it can reach: the
## hero's sword reaches the foes'.

## How many half hearts a strike takes.
@export var damage := 1


## Hurts every hurtbox in reach now, and says how many it hit.
func strike() -> int:
	var hits := 0
	for area in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox != null:
			hurtbox.take_hit(damage, global_position)
			hits += 1
	return hits
