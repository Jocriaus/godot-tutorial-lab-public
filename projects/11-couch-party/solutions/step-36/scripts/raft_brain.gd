# SPDX-License-Identifier: MIT
class_name RaftBrain
extends Brain
## Last One Standing's CPU: keeps to a spot of its own near the middle of the
## raft, the last of it to sink, and shoves a guest beside it only when the
## shove would knock them into the water. A normal CPU goes after them; an
## easy one shoves only who is in reach, and moves only once the plank under
## it cracks.

## Each seat's spot, in pixels from the raft's middle: seats 1 and 2 on the
## left, one above the other, and 3 and 4 on the right. Each is as near the
## water as the others, and none crosses another's path to get there.
const SPOTS: Array[Vector2] = [Vector2(-20, -8), Vector2(-20, 8), Vector2(20, -8), Vector2(20, 8)]
## How far a shove knocks a guest, in pixels: it slows evenly from its speed
## to a stop.
const KNOCK := Guest.KNOCK_SPEED * Guest.KNOCK_SPEED / (2.0 * Guest.KNOCK_FRICTION)
## How far a normal CPU goes after a guest it could knock in, in pixels.
const CHASE := 32.0

var _game: LastOneStanding


func _init(game: LastOneStanding) -> void:
	_game = game


func think() -> void:
	var normal := Party.cpu_level() == Party.CpuLevel.NORMAL
	if normal or not _game.is_whole(guest.position):
		goal = _game.middle + SPOTS[seat]
	else:
		goal = guest.position
	var pushovers: Array[Guest] = []
	for other in others():
		if _would_fall(other):
			pushovers.append(other)
	victim = nearest(pushovers, CHASE if normal else REACH)
	if victim != null:
		goal = victim.position


# Whether a shove from here would knock a guest off the raft: the point the
# knock leaves them at, the way the guest would face to shove, is water.
func _would_fall(other: Guest) -> bool:
	var way := facing_vector(other.position - guest.position)
	return not _game.holds(other.position + way * KNOCK)
