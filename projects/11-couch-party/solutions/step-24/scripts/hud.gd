# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The HUD: a corner for each seat. A minigame asks it to show each seat's
## points in place of its coins and trophies while it plays.

@onready var _screen: MarginContainer = $Screen


## Shows seat n's points from a minigame in its corner, or its coins and
## trophies again for -1.
func show_points(n: int, points: int) -> void:
	for corner: SeatCorner in _screen.get_children():
		if corner.seat == n:
			corner.show_points(points)
