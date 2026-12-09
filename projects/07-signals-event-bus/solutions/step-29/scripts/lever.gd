# SPDX-License-Identifier: MIT
class_name Lever
extends StaticBody2D
## A lever on the floor. Using it pulls it over, one way or the other. A
## lever with a channel also works doors anywhere in the dungeon.

## Emitted each time the lever is pulled: on is true when it is now on.
signal toggled(on: bool)

## A name shared with doors anywhere in the dungeon, such as vault: pulling
## the lever opens them or shuts them. Empty for a lever that only works
## things in its own room.
@export var channel: StringName

## Whether the lever is on.
var is_on := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	# The lever may have been pulled before this room was last left. A lever
	# on a channel shows how its channel stands; any other asks whether it
	# was marked. It is ready before its room, and before the gate below it
	# in the Scene dock, so they read the right is_on.
	if channel.is_empty():
		is_on = Game.is_marked(Game.id_of(self))
	else:
		is_on = Game.is_channel_on(channel)
	if is_on:
		_sprite.play(&"on")


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	is_on = not is_on
	_sprite.play(&"on" if is_on else &"off")
	_sound.play()
	toggled.emit(is_on)
	# News for the whole dungeon goes on the bus: the doors on this channel
	# may be in rooms that aren't even loaded. A lever with no channel
	# remembers itself: marked while on.
	if channel.is_empty():
		Game.mark(Game.id_of(self), is_on)
	else:
		Events.channel_changed.emit(channel, is_on)
