# SPDX-License-Identifier: MIT
class_name Dummy
extends Node2D
## A training dummy. Every so often it swings its stick, which hurts only on
## the frames where it is out; every few swings is a heavy one, which stuns.
## The sword makes it knock and wobble.

## The frames of each swing on which the stick is out.
const STRIKE_FRAMES: Array[int] = [1, 2]
const HEAVY_STRIKE_FRAMES: Array[int] = [2, 3]

## Seconds between the end of one swing and the start of the next.
@export var swing_every := 1.5
## Which swings are heavy: 3 makes every third one heavy, 0 makes none.
@export var heavy_every := 3

var _wait := 0.0
var _swings := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _stick: Hitbox = $StickHitbox
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_wait = swing_every
	_sprite.frame_changed.connect(_on_sprite_frame_changed)
	_sprite.animation_finished.connect(_on_sprite_animation_finished)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _sprite.animation != &"still":
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_swings += 1
	var heavy := heavy_every > 0 and _swings % heavy_every == 0
	_stick.heavy = heavy
	_sprite.play(&"heavy" if heavy else &"swing")


# The stick hurts only while it is out.
func _on_sprite_frame_changed() -> void:
	var out := false
	if _sprite.animation == &"swing":
		out = _sprite.frame in STRIKE_FRAMES
	elif _sprite.animation == &"heavy":
		out = _sprite.frame in HEAVY_STRIKE_FRAMES
	_stick.set_deferred(&"monitoring", out)


func _on_sprite_animation_finished() -> void:
	_sprite.play(&"still")
	_wait = swing_every


# The sword knocks on the dummy's wood, and makes it wobble unless it is in
# the middle of a swing.
func _on_hurtbox_hit(_damage: int, _from: Vector2, _heavy: bool) -> void:
	_sound.play()
	if _sprite.animation == &"still" or _sprite.animation == &"wobble":
		_sprite.play(&"wobble")
