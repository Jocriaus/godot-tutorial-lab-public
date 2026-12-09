# SPDX-License-Identifier: MIT
extends LevelState
## Through the gate and away: out of the player's hands, the hero walks off
## the right edge, and the level is finished.

## How far the hero walks on, in pixels, and how long it takes, in seconds.
const WALK_OUT := 64.0
const WALK_OUT_TIME := 0.7


func enter(_previous: StringName) -> void:
	level.hero.hold(&"run")
	var tween := level.create_tween()
	tween.tween_property(level.hero, ^"position:x", level.hero.position.x + WALK_OUT, WALK_OUT_TIME)
	tween.tween_callback(level.finish)
