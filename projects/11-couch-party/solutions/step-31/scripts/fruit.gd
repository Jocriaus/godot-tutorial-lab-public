# SPDX-License-Identifier: MIT
class_name Fruit
extends Node2D
## A fruit shaken from Fruit Basket's tree. It stands where it will land, on
## the grass, marked by a ring, and its sprite falls there from where it
## hung in the leaves, slowly at first and faster as it drops, drawn over the
## guests, while its shadow grows under it. Then it says it has landed.

## The fruit has reached the grass.
signal landed(fruit: Fruit)

## The kinds, in the order of their frames in props_small.png.
enum Kind { APPLE, PEAR, ROTTEN }

## The colour of a rotten fruit's ring; a good one's is white.
const ROTTEN_RING := Color(0.55, 0.33, 0.18)

## Which fruit it is: a rotten one stuns whoever catches it.
var kind := Kind.APPLE
## True while it falls.
var falling := false
## How long it has still to fall, in seconds.
var landing_in := 0.0
## How near where it lands a catcher's feet must be: its ring's radius.
var reach := 10.0

var _from := Vector2.ZERO
var _time := 0.0

@onready var _ring: Sight = $Ring
@onready var _sprite: Sprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow


## True for a rotten fruit.
func is_rotten() -> bool:
	return kind == Kind.ROTTEN


## Drops the fruit from `from`, where it hung, to where it stands, in `time`
## seconds.
func fall(from: Vector2, time: float) -> void:
	_sprite.frame = kind
	_ring.radius = reach
	_ring.colour = ROTTEN_RING if is_rotten() else Color.WHITE
	_from = from - position
	_time = time
	falling = true
	_drop_to(0.0)
	var drop := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	drop.tween_method(_drop_to, 0.0, 1.0, time)
	drop.tween_callback(_land)


## Lies on the grass a moment, fading, and is gone: a fruit nobody caught.
func spoil() -> void:
	var fade := create_tween()
	fade.tween_property(self, ^"modulate:a", 0.0, 0.6)
	fade.tween_callback(queue_free)


# Part of the way down, t from 0 to 1: across in a straight line, and down
# as a falling thing does, t squared, slow at first. The shadow grows from
# half its size.
func _drop_to(t: float) -> void:
	landing_in = _time * (1.0 - t)
	_sprite.position = Vector2(_from.x * (1.0 - t), _from.y * (1.0 - t * t)).round()
	_shadow.scale = Vector2.ONE * lerpf(0.5, 1.0, t)


func _land() -> void:
	falling = false
	_ring.hide()
	_sprite.z_index = 0
	landed.emit(self)
