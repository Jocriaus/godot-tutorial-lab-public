# SPDX-License-Identifier: MIT
class_name StarRow
extends HBoxContainer
## Three stars, filled in from the left: how well a level was cleared. Each
## level's row in the level select has one, and the end screen shows one for
## the level just cleared.

## The star shown for each star earned, and for each one not earned.
@export var star_full: Texture2D
@export var star_empty: Texture2D


## Fills in the first count stars and empties the rest.
func show_stars(count: int) -> void:
	for i in get_child_count():
		(get_child(i) as TextureRect).texture = star_full if i < count else star_empty
