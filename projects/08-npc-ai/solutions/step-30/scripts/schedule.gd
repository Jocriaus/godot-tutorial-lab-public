# SPDX-License-Identifier: MIT
class_name Schedule
extends Resource
## A villager's day: entries in the order of their hours. Each holds from its
## hour until the next one's, and before the first, the day's last entry
## still holds, from the day before.

@export var entries: Array[ScheduleEntry] = []


## The entry that holds at a time of day, in hours, or null with no entries.
func entry_at(hour: float) -> ScheduleEntry:
	if entries.is_empty():
		return null
	var current: ScheduleEntry = entries[-1]
	for entry in entries:
		if entry.hour <= hour:
			current = entry
	return current
