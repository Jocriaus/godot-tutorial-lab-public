# SPDX-License-Identifier: MIT
extends HeroState
## Fallen, out of hearts. The hero lies still; once the fall has played, the
## hero says so with its `fell` signal. While two play, a partner on their
## feet who stands near enough (the hero's HELP_REACH) and presses interact
## helps them up.

var _left := 0.0


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("down")


func physics_update(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			hero.fell.emit()
	var partner := hero.partner
	if partner != null and partner.can_help_partner() \
			and partner.input.is_action_just_pressed(&"interact"):
		hero.revive()
