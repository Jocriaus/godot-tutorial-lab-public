# SPDX-License-Identifier: MIT
class_name RoomCamera
extends Camera2D
## The runner's camera. It keeps the room's floor at the bottom of the
## screen whatever the screen's shape: on a 16:10 screen, such as a handheld
## PC's 1280 x 800, the game sees 20 more pixels of height, and they go above
## the ceiling, under the HUD.

## The rooms' height, in pixels: 11 rows of 16.
const ROOM_HEIGHT := 176


func _ready() -> void:
	get_viewport().size_changed.connect(_on_size_changed)
	_on_size_changed()


## Sets the top limit for a view this many pixels high.
func fit(view_height: float) -> void:
	limit_top = int(ROOM_HEIGHT - view_height)


func _on_size_changed() -> void:
	fit(get_viewport_rect().size.y)
