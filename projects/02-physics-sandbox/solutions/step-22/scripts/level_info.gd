# SPDX-License-Identifier: MIT
class_name LevelInfo
extends Resource
## One level's card: its title, its scene, how many shots it allows, and par,
## the shots a good player needs. One .tres file per level, in res://levels/.

## The name the level select shows.
@export var title := ""
## The level itself: a scene with a Level script on its root.
@export var scene: PackedScene
## How many shots the player has for the level.
@export_range(1, 9) var shots := 5
## The fewest shots the level can be cleared in, as far as anyone knows.
@export_range(1, 9) var par := 1


## Stars for clearing the level in a number of shots: 3 at or under par, 2 at
## par + 1, 1 for any other clear, and 0 for none (0 shots: not cleared).
func stars(shots_taken: int) -> int:
	if shots_taken <= 0:
		return 0
	if shots_taken <= par:
		return 3
	if shots_taken == par + 1:
		return 2
	return 1
