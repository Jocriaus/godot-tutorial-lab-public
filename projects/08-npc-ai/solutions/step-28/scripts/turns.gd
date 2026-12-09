# SPDX-License-Identifier: MIT
extends Node
## Hands out turns to think. Every villager's brain still thinks ten times a
## second, but not all in the same frame: each physics frame, the next few in
## the queue think, as many as it takes to go round everyone ten times a
## second. Forty villagers are six or seven a frame, not forty every sixth
## frame and none between. An autoload: villagers join the queue as they
## come into the scene tree and leave it as they go.

## Everyone who takes turns, in order.
var _queue: Array[Villager] = []
## The one whose turn is next.
var _next := 0
## Turns owed and not given yet: part of one, carried to the next frame.
var _owed := 0.0


## Puts a villager at the end of the queue.
func join(villager: Villager) -> void:
	_queue.append(villager)


## Takes a villager out of the queue. Those after them move up, and the
## turn stays with whoever was next.
func leave(villager: Villager) -> void:
	var index := _queue.find(villager)
	if index < 0:
		return
	_queue.remove_at(index)
	if index < _next:
		_next -= 1


## How many villagers take turns.
func size() -> int:
	return _queue.size()


func _physics_process(delta: float) -> void:
	# Each villager is owed a turn every THINK_TIME: with forty, that is 6.67
	# turns a frame at 60 fps, so a frame gives six or seven and carries the
	# part of a turn left over. No one thinks twice in a frame: after a long
	# frame, what is owed beyond one round is dropped, not saved up.
	_owed += _queue.size() * delta / Villager.THINK_TIME
	var turns := mini(floori(_owed), _queue.size())
	_owed = minf(_owed - turns, 1.0)
	for i in turns:
		if _next >= _queue.size():
			_next = 0
		_queue[_next].think()
		_next += 1
