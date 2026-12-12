# SPDX-License-Identifier: MIT
class_name WalkToPlace
extends VillagerLeaf
## An action: walks to the place of the villager's schedule entry and turns
## the way its marker points. RUNNING on the way, SUCCESS there. FAILURE if
## the schedule moves on during the walk, so the sequence starts again and
## IsActivity is asked about the new entry: a wander entry is then wandered,
## not walked to and stood in.

# The entry this walk set off for, or null before it sets off.
var _set_off_for: ScheduleEntry = null


func tick(_delta: float) -> Status:
	villager.doing = ""
	if _set_off_for != null and _set_off_for != villager.entry:
		_set_off_for = null
		return Status.FAILURE
	var place := villager.place_of(villager.entry)
	if place == null:
		return Status.FAILURE
	if not villager.is_walking() and villager.is_at(place.global_position):
		_set_off_for = null
		villager.settle(place)
		return Status.SUCCESS
	if not villager.is_walking() or not villager.is_heading_for(place.global_position):
		villager.walk_to(place.global_position)
	_set_off_for = villager.entry
	return Status.RUNNING


func interrupt() -> void:
	_set_off_for = null
	villager.stop()
