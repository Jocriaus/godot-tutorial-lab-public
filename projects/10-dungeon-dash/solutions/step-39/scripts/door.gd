# SPDX-License-Identifier: MIT
class_name Door
extends Node3D
## A doorway in the middle of one side of a room: its bars, the light that
## comes through it, Entry, where a hero who comes in by it stands, Exit, an
## area in the niche beyond the bars that tells when a hero walks out, and
## Lock, a locked door that the floor may put in the gap. It sits on the
## wall's inner face with its +Z pointing into the room, the side the bars
## keep clear. A room walls up each door the floor doesn't open.

## A hero walked out through the doorway, into the niche beyond it.
signal crossed
## A hero with a key unlocked the door.
signal unlocked

## The sides of a room, in the order of Room's open_doors flags.
enum Side { NORTH, EAST, SOUTH, WEST }

## What the locked door offers a hero by it, on their prompt.
const LOCK_VERB := "Unlock"

## Which side of the room it is on.
@export var side := Side.NORTH
## How many blocks high its gap in the wall is, from the floor.
@export_range(1, 3) var height := 2

## True while Lock blocks the gap.
var locked := false

@onready var _lock: StaticBody3D = $Lock


func _ready() -> void:
	($Exit as Area3D).body_entered.connect(func(_body: Node3D) -> void: crossed.emit())
	($Lock/Reach as Reach).used.connect(_on_lock_used)


## Locks the door: Lock shows in the gap and blocks it until a hero with a
## key uses it.
func lock() -> void:
	locked = true
	_show_lock(true)


## The cells of its gap in the room's Blocks, from the floor up. A door is a
## child of its room, so its position is in the room's space.
func gap_cells() -> Array[Vector3i]:
	# Half a block out of the room from the door is the middle of the gap.
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for level in height:
		cells.append(Vector3i(floori(middle.x), level, floori(middle.z)))
	return cells


## The cells of the niche outside its gap, from the floor below up to the
## tallest wall: the floor beyond the doorway and the walls round it. A room
## clears them when it walls the door up, so nothing sticks out of the room.
func niche_cells() -> Array[Vector3i]:
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for out in range(1, 3):
		for across in range(-1, 2):
			var at := middle - basis.z * out + basis.x * across
			for level in range(-1, 3):
				cells.append(Vector3i(floori(at.x), level, floori(at.z)))
	return cells


## Where a hero who comes in by this door stands, in the room's space.
func entry() -> Vector3:
	return transform * ($Entry as Node3D).position


# A hero by the locked door pressed interact. With a key, it opens for good;
# without one, it rattles and says why.
func _on_lock_used(_hero: Node3D) -> void:
	# A hidden Lock's Reach still sees heroes: hiding a node doesn't take it
	# out of physics.
	if not locked:
		return
	if Game.keys() == 0:
		($Lock/Locked as AudioStreamPlayer).play()
		Toast.show_message("Locked. The key is somewhere on this floor.")
		return
	Game.add_keys(-1)
	locked = false
	_show_lock(false)
	($Lock/Unlock as AudioStreamPlayer).play()
	unlocked.emit()


# Shows Lock in the gap with its shape on, on the walls' layer, so it stops
# heroes as a wall does, and offers to unlock it; or hides it with its shape
# off, offering nothing.
func _show_lock(shown: bool) -> void:
	_lock.visible = shown
	($Lock/Shape as CollisionShape3D).disabled = not shown
	($Lock/Reach as Reach).verb = LOCK_VERB if shown else ""
