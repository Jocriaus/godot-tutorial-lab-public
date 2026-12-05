# SPDX-License-Identifier: MIT
class_name Breakable
extends StaticBody2D
## Something that breaks after enough hits: a crate or a pot. Its Sprite's
## frame shows the damage, and it can leave something behind, such as a
## heart.

## Emitted once, when it breaks.
signal broken

const EFFECT := preload("res://scenes/effect.tscn")

## The hits it takes to break it.
@export var hits := 3
## The Sprite's frame when it is whole, damaged and broken.
@export var frame_whole := 12
@export var frame_cracked := 13
@export var frame_broken := 14
## The arena_effects animation to play as it breaks.
@export var debris: StringName = &"debris_crate"
## A scene to leave behind when it breaks, or nothing.
@export var drop: PackedScene

# Hits left before it breaks.
var _hits_left := 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _shape: CollisionShape2D = $Shape
@onready var _break_sound: AudioStreamPlayer = $BreakSound


func _ready() -> void:
	_hits_left = hits
	_sprite.frame = frame_whole


## True once it has broken.
func is_broken() -> bool:
	return _hits_left <= 0


## Called by whatever hits it: a shot, or the fighter's swing.
func take_hit(damage: int) -> void:
	if is_broken():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_sprite.frame = frame_cracked
		return
	_sprite.frame = frame_broken
	_shadow.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_break_sound.play()
	var bits := EFFECT.instantiate() as Effect
	bits.position = position
	get_parent().add_child(bits)
	bits.start(debris)
	if drop != null:
		var thing := drop.instantiate() as Node2D
		thing.position = position
		# A new area can't join the tree in the middle of a physics step.
		get_parent().add_child.call_deferred(thing)
	broken.emit()
