# SPDX-License-Identifier: MIT
class_name Board
extends Path2D
## The party board: a loop of spaces along the path round the park. The
## curve runs along the middle of the path, from the start beside the Prize
## Stall round to the start again, and a space stands every 48 px along it.
## The first is the start space, the Prize Stall's; the pattern fills the
## rest, again and again. Each space's plate is painted into the path on the
## Spaces layer.

## How far apart the spaces are along the curve, in pixels: three tiles.
const SPACING := 48.0
## The park TileSet's source for tiles_park.png, which holds the plates.
const PARK_SOURCE := 0

## The start space: the Prize Stall's.
@export var start: BoardSpace
## The spaces after the start, in order, again and again round the loop.
@export var pattern: Array[BoardSpace] = []

## Each space round the loop, from the start: what it is.
var spaces: Array[BoardSpace] = []

@onready var _plates: TileMapLayer = $Spaces


func _ready() -> void:
	# The curve's length need not be a whole number of spaces' worth: a
	# little over or under rounds to the nearest.
	var count := roundi(curve.get_baked_length() / SPACING)
	for n in count:
		var space := start if n == 0 else pattern[(n - 1) % pattern.size()]
		spaces.append(space)
		var cell := _plates.local_to_map(_plates.to_local(position_of(n)))
		_plates.set_cell(cell, PARK_SOURCE, space.tile)


## How far along the curve space n is, in pixels from the start.
func offset_of(n: int) -> float:
	return n * SPACING


## Where space n is in the park, on the middle of the path.
func position_of(n: int) -> Vector2:
	return point_at(offset_of(n))


## The point in the park a distance along the curve from the start, on the
## middle of the path. Past the end, it goes on round the loop again.
func point_at(offset: float) -> Vector2:
	return to_global(curve.sample_baked(fposmod(offset, curve.get_baked_length())))


## The space after space n, round the loop: after the last, the start. Or
## the space a number of steps on.
func next(n: int, steps := 1) -> int:
	return (n + steps) % spaces.size()


## True if a walk of a number of steps from space n passes the start, the
## Prize Stall's space, or ends on it.
func reaches_start(n: int, steps: int) -> bool:
	return n + steps >= spaces.size()
