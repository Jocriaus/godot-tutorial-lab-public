# SPDX-License-Identifier: MIT
class_name Room
extends Node3D
## A room of the dungeon. Every template is a scene inherited from
## room.tscn: 13 x 9 blocks, Blocks, with a Door in the middle of each
## side, wall torches and braziers, Spawns where foes may start, and the
## props and blocks the template adds. When it is ready it takes its
## floor's blocks, walls up the doors the floor didn't open, then bakes its
## own navigation mesh, so the mesh fits the room as it is. It tells when a
## hero walks out of a door.

## A hero walked out through the open door on `side`.
signal left(side: Door.Side)

## The room's middle, kept clear by every template: where the key and the
## chest stand.
const MIDDLE := Vector3(6.5, 0, 4.5)

## The doors the floor opens, one flag a side; the others are walled up
## when the room is ready.
@export_flags("North", "East", "South", "West") var open_doors := 15
## The floor's set of blocks: "cellars" (the ones the templates are painted
## with), "flooded" or "ember".
@export_enum("cellars", "flooded", "ember") var palette := "cellars"

# The block library in each set, made the first time a room needs it and
# shared by every room after.
static var _libraries: Dictionary[String, MeshLibrary] = {}

# The physics frame the room was built in.
var _built := 0

@onready var _blocks: GridMap = $Blocks
@onready var _navigation: NavigationRegion3D = $Navigation


func _ready() -> void:
	_built = Engine.get_physics_frames()
	_paint()
	for door in doors():
		if not is_open(door.side):
			_wall_up(door)
		else:
			door.crossed.connect(_on_door_crossed.bind(door.side))
	# Blocks makes its colliders at the end of the frame: bake after that.
	_bake.call_deferred()


# A hero walked out of the door on `side`. A hero coming in stands at a
# door's Entry from the frame the room is built, but on the next physics
# frame the Exit on the side they came out of, made where the old room's
# was, can still report them, though they stand across the room: a
# crossing that soon doesn't count.
func _on_door_crossed(side: Door.Side) -> void:
	if Engine.get_physics_frames() - _built < 2:
		return
	left.emit(side)


## True if the floor opened the door on `side`.
func is_open(side: Door.Side) -> bool:
	return open_doors & (1 << side) != 0


## The room's doors; once it is ready, only the open ones are left.
func doors() -> Array[Door]:
	var found: Array[Door] = []
	for child in get_children():
		if child is Door:
			found.append(child)
	return found


## The door on `side`, or null if there is none.
func door_on(side: Door.Side) -> Door:
	for door in doors():
		if door.side == side:
			return door
	return null


## Puts the block named `block` (as in the block library: "stairs", "wall")
## in a cell of the room's Blocks.
func put_block(cell: Vector3i, block: String) -> void:
	_blocks.set_cell_item(cell, _blocks.mesh_library.find_item_by_name(block))


## Where foes may start, in the room's space.
func spawn_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for marker: Node3D in $Spawns.get_children():
		points.append(marker.position)
	return points


# Fills the door's gap with wall blocks, clears its niche outside, and takes
# the door away, with its bars and its light.
func _wall_up(door: Door) -> void:
	var wall := _blocks.mesh_library.find_item_by_name("wall")
	for cell in door.gap_cells():
		_blocks.set_cell_item(cell, wall)
	for cell in door.niche_cells():
		_blocks.set_cell_item(cell, GridMap.INVALID_CELL_ITEM)
	remove_child(door)
	door.free()


# Gives Blocks the library of the floor's set: a copy of the templates' own,
# each block's mesh copied with the set's material on it. The library in
# the scene stays as it is, so the editor and the other floors keep theirs.
func _paint() -> void:
	if palette == "cellars":
		return
	if not _libraries.has(palette):
		var library := _blocks.mesh_library.duplicate() as MeshLibrary
		for id in library.get_item_list():
			var mesh := library.get_item_mesh(id).duplicate() as PrimitiveMesh
			mesh.material = load("res://assets/art/block_%s_%s.tres" % [
					library.get_item_name(id), palette])
			library.set_item_mesh(id, mesh)
		_libraries[palette] = library
	_blocks.mesh_library = _libraries[palette]


# Bakes a navigation mesh from the room's own colliders, its blocks and its
# props, with the settings of the one in the scene; the region then uses
# it. Baked here, every template gets a mesh of its own with nothing to
# redo after painting, and it fits the doors as the floor set them.
func _bake() -> void:
	var mesh := _navigation.navigation_mesh.duplicate() as NavigationMesh
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_navigation.navigation_mesh = mesh
