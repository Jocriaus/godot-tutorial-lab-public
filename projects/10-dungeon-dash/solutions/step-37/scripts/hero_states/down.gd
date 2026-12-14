# SPDX-License-Identifier: MIT
extends HeroState
## Fallen, out of hearts. The hero lies still; once the fall has played, the
## hero says so with its `fell` signal. While two play, a partner on their
## feet who stands within REACH metres and presses interact helps them up.

## How near the partner must stand, in metres.
const REACH := 1.2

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
	if partner != null and not partner.is_down() \
			and hero.global_position.distance_to(partner.global_position) <= REACH \
			and partner.input.is_action_just_pressed(&"interact"):
		hero.revive()
