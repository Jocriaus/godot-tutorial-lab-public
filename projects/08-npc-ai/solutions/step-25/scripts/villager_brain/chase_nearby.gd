# SPDX-License-Identifier: MIT
class_name ChaseNearby
extends VillagerLeaf
## A condition: SUCCESS when the villager is out of doors and a guard is
## chasing someone within `radius` metres of them.

## How near a chase must come, in metres.
@export var radius := 5.0


func tick(_delta: float) -> Status:
	if not villager.inside and villager.nearest_chase(radius) != null:
		return Status.SUCCESS
	return Status.FAILURE
