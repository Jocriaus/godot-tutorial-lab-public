# SPDX-License-Identifier: MIT
extends Camera2D
## The camera that follows the hero. It looks a little ahead, the way the
## hero faces, and glides there when the hero turns round.

## How far ahead the camera looks, in pixels.
const LOOK_AHEAD := 24.0
## How quickly it glides to its new place: the larger, the quicker.
const GLIDE := 3.0

@onready var _hero := get_parent() as Hero


func _process(delta: float) -> void:
	var target := _hero.facing * LOOK_AHEAD
	# The same share of the way is covered each second, whatever the frame rate.
	offset.x = lerpf(offset.x, target, 1.0 - exp(-GLIDE * delta))
