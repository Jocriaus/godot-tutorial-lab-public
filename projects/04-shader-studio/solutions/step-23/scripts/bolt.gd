# SPDX-License-Identifier: MIT
class_name Bolt
extends AnimatedSprite2D
## The lantern's bolt: a short flash of lightning drawn from one point to
## another, which frees itself when its animation ends.

## How long the bolt's picture is, in pixels, from its first to its last.
const LENGTH := 28.0


## Draws the bolt from one place to another, both in global coordinates.
func strike(from: Vector2, to: Vector2) -> void:
	global_position = (from + to) / 2.0
	rotation = from.angle_to_point(to)
	# The picture runs left to right, so stretching X makes it reach.
	scale.x = maxf(from.distance_to(to), 1.0) / LENGTH
	play(&"zap")
	await animation_finished
	queue_free()
