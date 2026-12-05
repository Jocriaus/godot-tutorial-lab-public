# SPDX-License-Identifier: MIT
extends Control
## The calibration picture for Options > Screen margin: a bracket in each
## corner of the safe area. The player raises the margin until all four
## brackets are fully on their screen.

## A bracket's arm length and thickness, in pixels.
const ARM := 12.0
const THICK := 2.0
const COLOUR := Color("fcf178")


func _ready() -> void:
	Settings.applied.connect(queue_redraw)


func _draw() -> void:
	var safe := SafeArea.safe_rect(size, Settings.screen_margin)
	# Each corner, and the way its two arms point.
	var corners: Array[Array] = [
		[safe.position, Vector2(1, 1)],
		[Vector2(safe.end.x, safe.position.y), Vector2(-1, 1)],
		[Vector2(safe.position.x, safe.end.y), Vector2(1, -1)],
		[safe.end, Vector2(-1, -1)],
	]
	for corner in corners:
		var at: Vector2 = corner[0]
		var way: Vector2 = corner[1]
		draw_rect(Rect2(at, Vector2(ARM * way.x, THICK * way.y)).abs(), COLOUR)
		draw_rect(Rect2(at, Vector2(THICK * way.x, ARM * way.y)).abs(), COLOUR)
