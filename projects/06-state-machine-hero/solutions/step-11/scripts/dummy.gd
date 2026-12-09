# SPDX-License-Identifier: MIT
class_name Dummy
extends Node2D
## A training dummy. Every so often it swings its stick, which hurts only on
## the frames where it is out. The sword makes it wobble.

## The frames of the swing on which the stick is out.
const STRIKE_FRAMES: Array[int] = [1, 2]

## Seconds between the end of one swing and the start of the next.
@export var swing_every := 1.5

var _wait := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _stick: Hitbox = $StickHitbox
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_wait = swing_every
	_sprite.frame_changed.connect(_on_sprite_frame_changed)
	_sprite.animation_finished.connect(_on_sprite_animation_finished)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _sprite.animation != &"still":
		return
	_wait -= delta
	if _wait <= 0.0:
		_sprite.play(&"swing")


# The stick hurts only while it is out.
func _on_sprite_frame_changed() -> void:
	var out := _sprite.animation == &"swing" and _sprite.frame in STRIKE_FRAMES
	_stick.set_deferred(&"monitoring", out)


func _on_sprite_animation_finished() -> void:
	_sprite.play(&"still")
	_wait = swing_every


# The sword makes the dummy wobble, unless it is in the middle of a swing.
func _on_hurtbox_hit(_damage: int, _from: Vector2) -> void:
	if _sprite.animation != &"swing":
		_sprite.play(&"wobble")
