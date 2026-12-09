# SPDX-License-Identifier: MIT
class_name Shrine
extends Area2D
## A standing stone with a leaf carved in it. The first time the hero
## touches it, the leaf lights up and it reports to its level, which saves
## the run there: Continue starts at the last lit shrine.

## Emitted the first time the hero touches it.
signal reached(shrine: Shrine)

## The sheet's frames: the stone dark, and lit.
const DARK_FRAME := 0
const LIT_FRAME := 1

## The shrine's checkpoint in its level, from 1. The level's start is 0.
@export var number := 1

## Whether it is lit.
var lit := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Lights the shrine: with its chime when the hero has just touched it,
## quietly for one the save already has.
func light(quietly := false) -> void:
	lit = true
	_sprite.frame = LIT_FRAME
	if not quietly:
		_sound.play()


func _on_body_entered(body: Node2D) -> void:
	if body is Hero and not lit:
		light()
		reached.emit(self)
