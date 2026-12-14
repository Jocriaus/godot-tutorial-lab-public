# SPDX-License-Identifier: MIT
class_name FloorPlan extends RefCounted
## One floor's rooms on a 5 x 5 grid, made from the seed: which cells hold a
## room, what each room is for, which of its doors open, and the template it
## is built from. The same two generators always make the same floor.

## What a room is for.
enum Kind { START, FIGHT, KEY, CHEST, STAIRS }

## The grid's width and height, in rooms.
const SIZE := 5
## The cell one step through each side, in Door.Side's order: north first.
## North is up the grid, as it is up the screen.
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
## A letter for each Kind on the printed map: S start, F fight, K key,
## C chest, D the stairs down.
const LETTERS := "SFKCD"
## How many fight rooms a floor has.
const FIGHTS_LEAST := 3
const FIGHTS_MOST := 5

## The room a floor starts in: the middle of the grid.
var start := Vector2i(2, 2)
## Every room's Kind, by its cell, in the order the walk made them.
var kinds: Dictionary[Vector2i, Kind] = {}
## Every room's open doors, as Room.open_doors: one bit per Door.Side.
var doors: Dictionary[Vector2i, int] = {}
## Every room's template: the path of a scene in scenes/rooms.
var templates: Dictionary[Vector2i, String] = {}
## The locked door: the room beside the stairs room, and the side of it the
## stairs room is on.
var lock_room := Vector2i(2, 2)
var lock_side := Door.Side.NORTH


## Makes a floor. `layout` walks out the rooms and `picks` chooses their
## templates from `scenes`, so a new template changes which rooms look how,
## never where they are.
static func make(layout: RandomNumberGenerator, picks: RandomNumberGenerator,
		scenes: PackedStringArray) -> FloorPlan:
	var plan := FloorPlan.new()
	var count := layout.randi_range(FIGHTS_LEAST, FIGHTS_MOST) + 4
	var made: Array[Vector2i] = [plan.start]
	plan.doors[plan.start] = 0
	# A walk from the start, one random side at a time. Stepping off the
	# grid is a step not taken; stepping into a room already made just walks
	# there. A door opens only when the walk steps into a new cell, so each
	# room has exactly one door back towards the start: no loops, and every
	# room is reachable.
	var at := plan.start
	while made.size() < count:
		var side := layout.randi_range(0, 3)
		var next := at + STEPS[side]
		if next.x < 0 or next.y < 0 or next.x >= SIZE or next.y >= SIZE:
			continue
		if not plan.doors.has(next):
			plan.doors[at] |= 1 << side
			plan.doors[next] = 1 << ((side + 2) % 4)
			made.append(next)
		at = next
	for room in made:
		plan.kinds[room] = Kind.FIGHT
		plan.templates[room] = scenes[picks.randi_range(0, scenes.size() - 1)]
	plan.kinds[plan.start] = Kind.START
	# The rooms but the start, farthest first; rooms as far as each other
	# keep the order the walk made them in.
	var steps := plan.steps_from_start()
	var rest := made.slice(1)
	rest.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return steps[a] > steps[b] or (steps[a] == steps[b] and made.find(a) < made.find(b)))
	# The stairs go in the farthest room. On a walk with no loops that room
	# has one door, so locking that door (step 25) shuts the stairs away and
	# nothing else. The key and the chest take the farthest rooms left with
	# one door, or else the farthest rooms left.
	plan.kinds[rest[0]] = Kind.STAIRS
	for side in 4:
		if plan.doors[rest[0]] & (1 << side) != 0:
			plan.lock_room = rest[0] + STEPS[side]
			plan.lock_side = ((side + 2) % 4) as Door.Side
	for kind: Kind in [Kind.KEY, Kind.CHEST]:
		plan.kinds[plan._farthest_fight(rest)] = kind
	return plan


## How many doors each room is from the start, by its cell.
func steps_from_start() -> Dictionary[Vector2i, int]:
	var steps: Dictionary[Vector2i, int] = {start: 0}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for side in 4:
			var next := at + STEPS[side]
			if doors[at] & (1 << side) != 0 and not steps.has(next):
				steps[next] = steps[at] + 1
				queue.append(next)
	return steps


## How many doors a room has.
func door_count(at: Vector2i) -> int:
	var count := 0
	for side in 4:
		if doors[at] & (1 << side) != 0:
			count += 1
	return count


## The floor as a map, for the Output panel: a letter for each room, a dot
## for each empty cell, and a dash or a bar for each door between rooms.
func _to_string() -> String:
	var lines := PackedStringArray()
	for y in SIZE:
		var rooms := ""
		var below := ""
		for x in SIZE:
			var at := Vector2i(x, y)
			var open: int = doors.get(at, 0)
			rooms += LETTERS[kinds[at]] if kinds.has(at) else "."
			rooms += "-" if open & (1 << Door.Side.EAST) != 0 else " "
			below += "| " if open & (1 << Door.Side.SOUTH) != 0 else "  "
		lines.append(rooms.strip_edges(false, true))
		if y < SIZE - 1:
			lines.append(below.strip_edges(false, true))
	return "\n".join(lines)


# The first room in `rooms` that is still a fight and has one door, or if
# none has, the first that is still a fight.
func _farthest_fight(rooms: Array[Vector2i]) -> Vector2i:
	for room in rooms:
		if kinds[room] == Kind.FIGHT and door_count(room) == 1:
			return room
	for room in rooms:
		if kinds[room] == Kind.FIGHT:
			return room
	return start
