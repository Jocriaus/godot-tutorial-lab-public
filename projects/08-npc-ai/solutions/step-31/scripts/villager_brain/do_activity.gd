# SPDX-License-Identifier: MIT
class_name DoActivity
extends VillagerLeaf
## An action: does what the schedule entry says, at its place: works, with
## a note over the head, chats, with dots, or at home goes in. RUNNING until
## the entry ends, then SUCCESS.

# The entry being done, or null before it starts.
var _entry: ScheduleEntry = null


func tick(_delta: float) -> Status:
	if _entry == null:
		_entry = villager.entry
		villager.doing = _entry.activity
		if _entry.activity == "home":
			villager.go_in()
	if villager.entry != _entry:
		_entry = null
		villager.doing = ""
		return Status.SUCCESS
	return Status.RUNNING


func interrupt() -> void:
	_entry = null
	villager.doing = ""
