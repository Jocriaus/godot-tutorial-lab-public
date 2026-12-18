# SPDX-License-Identifier: MIT
class_name Doll
extends Node2D
## A guest's paper doll: one AnimatedSprite2D for each layer, bottom to top,
## all drawn on the same grid, so a frame is the same pose on every layer. A
## character says what the body, tail, hair and hat wear; a layer with
## nothing to wear hides. The outfit and hat use the doll's material, which
## swaps their key ramp for the seat's colour.

## Who the doll is. Empty keeps the sheets the scene was saved with.
@export var character: Character:
	set(value):
		character = value
		if is_node_ready():
			_wear()
## The seat colour on the tee and hat, from 0: one of SeatColours.NAMES.
@export_range(0, 5) var colour := 0:
	set(value):
		colour = value
		material = SeatColours.material(value)

@onready var _body: AnimatedSprite2D = $Body
@onready var _tail: AnimatedSprite2D = $Tail
@onready var _hair: AnimatedSprite2D = $Hair
@onready var _hat: AnimatedSprite2D = $Hat


func _ready() -> void:
	material = SeatColours.material(colour)
	if character != null:
		_wear()


## Plays one animation on every layer that wears a sheet. Each starts it on
## the same frame, so the layers stay together. Asked for the animation it
## is playing, a layer carries on with it, as walking asks every step, unless
## `from_start` is true: then every layer starts again from the first frame.
func play(animation: StringName, from_start := false) -> void:
	for layer: AnimatedSprite2D in get_children():
		if layer.sprite_frames != null:
			layer.play(animation)
			if from_start:
				layer.frame = 0


## Shows one frame of an animation on every layer, held still: a pose kept,
## such as standing with something in both hands. play() moves on from it.
func hold(animation: StringName, frame: int) -> void:
	for layer: AnimatedSprite2D in get_children():
		if layer.sprite_frames != null:
			layer.animation = animation
			layer.frame = frame
			layer.pause()


func _wear() -> void:
	var sheets: Dictionary[AnimatedSprite2D, SpriteFrames] = {
		_body: character.body, _tail: character.tail, _hair: character.hair, _hat: character.hat,
	}
	for layer in sheets:
		layer.sprite_frames = sheets[layer]
		layer.visible = sheets[layer] != null
	# The new sheets start from their first frame: start every layer again,
	# together.
	play(_body.animation)
