# SPDX-License-Identifier: MIT
class_name BTSelector
extends BTNode
## Picks the first branch that applies. Every tick it tries its children in
## order, from the first, and does what the first one that doesn't fail
## does: SUCCESS or RUNNING. Only if every child fails does it fail. As it
## starts from the first child each time, an earlier branch takes over as
## soon as it applies, and the one that was running is interrupted.

# The child that said RUNNING last tick, or null.
var _running: BTNode = null


func tick(delta: float) -> Status:
	for child in branches():
		var status := child.tick(delta)
		if status == Status.FAILURE:
			continue
		chosen = child
		if _running != null and _running != child:
			_running.interrupt()
		_running = child if status == Status.RUNNING else null
		return status
	_running = null
	chosen = null
	return Status.FAILURE


func interrupt() -> void:
	if _running != null:
		_running.interrupt()
		_running = null
