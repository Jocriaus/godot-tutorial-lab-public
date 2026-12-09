# SPDX-License-Identifier: MIT
class_name TellGuard
extends VillagerLeaf
## An action: runs to the nearest guard who knows of nothing yet, calls out,
## and tells them where the stranger was seen, on the event bus. RUNNING on
## the way, SUCCESS once told, FAILURE if every guard knows already.

## How near the guard the villager must be to tell them, in metres.
@export var reach := 2.0

# The guard the villager is running to, and where they last aimed.
var _guard: Guard = null
var _aim := Vector3.ZERO


func tick(_delta: float) -> Status:
	if _guard == null or not knows_nothing(_guard):
		_guard = _nearest_guard()
	if _guard == null:
		return Status.FAILURE
	villager.doing = "report"
	var to_guard := _guard.global_position - villager.global_position
	to_guard.y = 0.0
	if to_guard.length() <= reach:
		villager.stop()
		villager.face(to_guard)
		villager.call_out()
		Events.stranger_reported.emit(villager.stranger_at, _guard)
		_guard = null
		return Status.SUCCESS
	# After them, and after them again once they have walked on a metre.
	if not villager.is_walking() or _aim.distance_to(_guard.global_position) > 1.0:
		_aim = _guard.global_position
		villager.walk_to(_aim, villager.run_speed)
	return Status.RUNNING


func interrupt() -> void:
	_guard = null
	villager.stop()


## Whether a guard knows of nothing yet: not chasing anyone, and their
## suspicion meter empty.
static func knows_nothing(guard: Guard) -> bool:
	return not guard.alarmed and guard.suspicion <= 0.0


# The nearest guard who knows of nothing yet, or null.
func _nearest_guard() -> Guard:
	var nearest: Guard = null
	var best := INF
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(villager.global_position)
		if knows_nothing(guard) and distance < best:
			best = distance
			nearest = guard
	return nearest
