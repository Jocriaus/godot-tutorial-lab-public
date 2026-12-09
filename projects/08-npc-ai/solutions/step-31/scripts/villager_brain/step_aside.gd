# SPDX-License-Identifier: MIT
class_name StepAside
extends VillagerLeaf
## An action: steps out of a chase's way, `distance` metres to the side of
## the chasing guard's run (or away from them, if they stand), then turns
## to watch. RUNNING on the way, SUCCESS there.

## How far to step, in metres.
@export var distance := 3.0

# Whether the villager is on the way.
var _going := false


func tick(_delta: float) -> Status:
	villager.doing = ""
	var guard := villager.nearest_chase(INF)
	if not _going:
		if guard == null:
			return Status.SUCCESS
		villager.walk_to(villager.global_position + _aside_from(guard) * distance)
		_going = true
		return Status.RUNNING
	if villager.is_walking():
		return Status.RUNNING
	_going = false
	if guard != null:
		villager.face(guard.global_position - villager.global_position)
	return Status.SUCCESS


func interrupt() -> void:
	_going = false
	villager.stop()


# Out of the way: to the guard's side of their run, the side the villager
# is on.
func _aside_from(guard: Guard) -> Vector3:
	var away := villager.global_position - guard.global_position
	away.y = 0.0
	var run := Vector3(guard.velocity.x, 0.0, guard.velocity.z)
	if run.length() > 0.1:
		var side := run.cross(Vector3.UP)
		away = side if side.dot(away) >= 0.0 else -side
	return away.normalized() if not away.is_zero_approx() else Vector3.RIGHT
