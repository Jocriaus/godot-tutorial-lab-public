# SPDX-License-Identifier: MIT
class_name WalkToPlace
extends VillagerLeaf
## An action: walks to the place of the villager's schedule entry and turns
## the way its marker points. RUNNING on the way, SUCCESS there.


func tick(_delta: float) -> Status:
	villager.doing = ""
	var place := villager.place_of(villager.entry)
	if place == null:
		return Status.FAILURE
	if not villager.is_walking() and villager.is_at(place.global_position):
		villager.settle(place)
		return Status.SUCCESS
	if not villager.is_walking() or not villager.is_heading_for(place.global_position):
		villager.walk_to(place.global_position)
	return Status.RUNNING


func interrupt() -> void:
	villager.stop()
