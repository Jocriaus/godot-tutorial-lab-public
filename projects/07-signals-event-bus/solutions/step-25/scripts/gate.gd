# SPDX-License-Identifier: MIT
class_name Gate
extends StaticBody2D
## A portcullis in a north archway. It is up while every one of its levers
## is on, and down again as soon as one is off.

## The levers that raise the gate: pick them in the Inspector.
@export var levers: Array[Lever] = []

## Whether the gate is up, or going up.
var is_open := false

## Which of the levers are on, in the same order as levers.
var _on: Array[bool] = []

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	for i in levers.size():
		_on.append(levers[i].is_on)
		# Every lever sends the same toggled(on). bind(i) adds the lever's
		# place in the list to each call, after the signal's own value, so
		# one function can tell the levers apart.
		levers[i].toggled.connect(_on_lever_toggled.bind(i))
	# Every lever was left on, on an earlier visit: the gate is up already.
	if not _on.is_empty() and not _on.has(false):
		is_open = true
		_shape.disabled = true
		_sprite.play(&"open")


func _on_lever_toggled(on: bool, index: int) -> void:
	_on[index] = on
	_set_open(not _on.has(false))


func _set_open(open: bool) -> void:
	if open == is_open:
		return
	is_open = open
	# As the door: the shape follows once physics has finished its step.
	_shape.set_deferred(&"disabled", open)
	if open:
		_sprite.play(&"opening")
	else:
		_sprite.play_backwards(&"opening")
	_sound.play()


# Connected in the Signals dock: the Sprite's animation_finished.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")
