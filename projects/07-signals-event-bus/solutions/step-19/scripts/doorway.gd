# SPDX-License-Identifier: MIT
class_name Doorway
extends Area2D
## A way out of a room. It knows where it leads, and says so when the
## adventurer steps in; it doesn't know how rooms are changed.

## Emitted when the adventurer steps in, with the room it leads to and the
## entry to come in by there.
signal entered(room_name: String, entry: StringName)

## The room this doorway leads to: its scene's name in scenes/rooms/.
@export var to_room := ""
## Where to come in, in that room: the name of one of its Entries markers.
@export var to_entry: StringName


# Connected in the Signals dock: the Doorway's own body_entered.
func _on_body_entered(_body: Node2D) -> void:
	entered.emit(to_room, to_entry)
