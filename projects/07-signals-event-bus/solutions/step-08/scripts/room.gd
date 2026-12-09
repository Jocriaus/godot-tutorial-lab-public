# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position
