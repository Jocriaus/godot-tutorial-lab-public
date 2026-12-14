# SPDX-License-Identifier: MIT
extends ArcherState
## Backs away from the hero along the navigation mesh, to a spot a few metres
## further off, then watches again. A rest, its Cooldown, follows, so an
## archer with its back to a wall stands and shoots.

## How far it tries to go, in metres.
const STEP := 3.0
## The longest it walks, in seconds.
const WALK_LIMIT := 1.2

var _spot := Vector3.ZERO
var _left := 0.0

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	archer.show_action("walk")
	var hero := archer.nearest_hero()
	var away := -archer.way_to(hero) if hero != null else Vector3.ZERO
	_spot = archer.global_position + away * STEP
	_left = WALK_LIMIT


func exit() -> void:
	_cooldown.start()


func physics_update(delta: float) -> void:
	_left -= delta
	if archer.go_to(_spot, archer.walk_speed) or _left <= 0.0:
		machine.transition_to(&"Watch")
