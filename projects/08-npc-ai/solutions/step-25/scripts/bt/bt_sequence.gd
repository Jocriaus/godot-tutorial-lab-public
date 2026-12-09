# SPDX-License-Identifier: MIT
class_name BTSequence
extends BTNode
## Does its children one after another, each until it succeeds, and succeeds
## when the last one has. The first child to fail makes it fail, and it
## starts again from the first next time. A child that says RUNNING is where
## the next tick carries on: the children before it have succeeded already
## and aren't asked again.

# The child to tick next.
var _current := 0


func tick(delta: float) -> Status:
	var children := branches()
	while _current < children.size():
		var status := children[_current].tick(delta)
		chosen = children[_current]
		if status == Status.RUNNING:
			return Status.RUNNING
		if status == Status.FAILURE:
			_current = 0
			return Status.FAILURE
		_current += 1
	_current = 0
	return Status.SUCCESS


func interrupt() -> void:
	var children := branches()
	if _current < children.size():
		children[_current].interrupt()
	_current = 0
