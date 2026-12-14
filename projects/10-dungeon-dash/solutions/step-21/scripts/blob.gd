# SPDX-License-Identifier: MIT
class_name Blob
extends Foe
## The mire blob. Its Machine decides what it does: wander near home, chase
## the nearest hero along the navigation mesh, lunge when near, and flinch
## when hit, thrown back, or burst on its last hit. Its Bite is a Hitbox that
## reaches the heroes' hurtboxes. What every foe does is in Foe.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

## Speeds, in metres a second: hopping about, and after a hero.
@export var wander_speed := 0.8
@export var chase_speed := 2.0
## How near a hero must come for the blob to give chase, and how far away
## they must get for it to give up, in metres.
@export var sight := 4.0
@export var give_up := 6.0
## How near it must be to lunge, in metres.
@export var lunge_range := 1.6

## Where it wanders about: where it started.
var home := Vector3.ZERO

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _material := ShaderMaterial.new()
@onready var _bite: Hitbox = $Bite


func _ready() -> void:
	super()
	home = global_position
	# The flash shader, as on the hero's doll: a material of its own, which
	# _process() hands the frame's sheet.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))


## Turns left or right: the sheet's blob looks right, so left is flipped.
func face(way: Vector3) -> void:
	if absf(way.x) > 0.01:
		_picture.flip_h = way.x < 0.0


func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	_picture.play(action)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(action):
		total += frames.get_frame_duration(action, i)
	return total / frames.get_animation_speed(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()
