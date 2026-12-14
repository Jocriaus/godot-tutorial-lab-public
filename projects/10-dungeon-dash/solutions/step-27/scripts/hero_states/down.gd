# SPDX-License-Identifier: MIT
extends HeroState
## Fallen, out of hearts. The hero lies still for good; once the fall has
## played, the hero says so with its `fell` signal.

var _left := 0.0


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("down")


func physics_update(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			hero.fell.emit()
