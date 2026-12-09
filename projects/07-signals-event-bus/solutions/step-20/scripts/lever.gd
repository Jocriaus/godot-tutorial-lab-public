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
	# A lever on a channel shows how its channel stands: it may have been
	# pulled before this room was last left.
	if not channel.is_empty() and Game.is_channel_on(channel):
		is_on = true
		_sprite.play(&"on")


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	is_on = not is_on
	_sprite.play(&"on" if is_on else &"off")
	_sound.play()
	toggled.emit(is_on)
	# News for the whole dungeon goes on the bus: the doors on this channel
	# may be in rooms that aren't even loaded.
	if not channel.is_empty():
		Events.channel_changed.emit(channel, is_on)
