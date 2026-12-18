# SPDX-License-Identifier: MIT
class_name Sight
extends Node2D
## The cannon's sight: a ring as wide as a shot's blast, with a tick on
## each side and a dot in the middle, drawn in the colour of the seat that
## aims it. Drawn in code, with whole pixels, so it needs no art of its own.

## The ring's radius, in pixels: the cannon's blast.
@export var radius := 12.0:
	set(value):
		radius = value
		queue_redraw()
## The colour it is drawn in.
@export var colour := Color.WHITE:
	set(value):
		colour = value
		queue_redraw()


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, colour, 1.0)
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_line(way * (radius - 3.0), way * (radius + 3.0), colour, 1.0)
	draw_rect(Rect2(-1, -1, 2, 2), colour)
