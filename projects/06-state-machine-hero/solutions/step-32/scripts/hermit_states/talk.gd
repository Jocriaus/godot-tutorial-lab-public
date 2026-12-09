# SPDX-License-Identifier: MIT
extends HermitState
## Talking to the hero, a bubble at a time, until the lines run out or the
## hero walks off. Then he goes back to whatever he was doing: the state
## below on the stack.

## How long a line stays once it is all there.
const READ_TIME := 2.0
## Further than this from him, and the hero has walked off.
const WALK_AWAY := 48.0

var _lines: PackedStringArray = []
var _line := 0
var _read_for := 0.0


func enter(previous: StringName) -> void:
	hermit.walk(0.0)
	hermit.play(&"talk")
	# Back from fleeing, he picks up where he was; otherwise from the top.
	if previous != &"Flee":
		_lines = hermit.talk_lines()
		_line = 0
	_say()


func exit() -> void:
	hermit.bubble.close()


func physics_update(delta: float) -> void:
	if hermit.hero_distance() > WALK_AWAY:
		machine.pop_state()
		return
	if not hermit.bubble.done():
		return
	if _lines[_line] == Hermit.HEAL_LINE:
		hermit.heal()
	_read_for += delta
	if _read_for < READ_TIME:
		return
	_line += 1
	if _line < _lines.size():
		_say()
	else:
		machine.pop_state()


func _say() -> void:
	_read_for = 0.0
	hermit.face(hermit.hero.global_position.x)
	hermit.bubble.say(_lines[_line], _line < _lines.size() - 1)
