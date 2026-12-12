# SPDX-License-Identifier: MIT
class_name Hen
extends Node2D
## A hen in the yard. Her Timer says how long she keeps at what she is
## doing; at each timeout she picks something new (wander, peck or sit) and
## a new wait, drawn at random, so no two hens move in step. Talk to her and
## she clucks.

## Walking speed, in pixels a second.
const SPEED := 20.0
## How long the cluck bubble shows, in seconds.
const CLUCK_TIME := 1.2

## The yard she stays in, in her parent's coordinates. The hen house sets it.
var yard := Rect2(8, 52, 112, 40)

var _facing := "down"
var _target := Vector2.ZERO
var _walking := false
# Counts the clucks, so an older cluck's wait can tell a newer one started.
var _clucks := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _timer: Timer = $Timer
@onready var _bubble: AnimatedSprite2D = $Bubble
@onready var _cluck_sound: AudioStreamPlayer2D = $CluckSound


func _ready() -> void:
	# Each hen's first wait is drawn too, so three hens don't all start at
	# once.
	_timer.start(randf_range(0.2, 2.0))


func _process(delta: float) -> void:
	if _walking:
		position = position.move_toward(_target, SPEED * delta)
		if position == _target:
			_walking = false
			_sprite.play("idle_" + _facing)


# Connected in the Node dock: the Timer's timeout. Timer is one-shot: it
# runs once, and start() runs it again with a new wait_time.
func _on_timer_timeout() -> void:
	var roll := randf()
	if roll < 0.5:
		_wander()
		_timer.start(randf_range(2.0, 4.0))
	elif roll < 0.8:
		_walking = false
		_sprite.play("peck_" + _facing)
		_timer.start(randf_range(1.0, 2.0))
	else:
		_walking = false
		_sprite.play("sit_" + _facing)
		_timer.start(randf_range(3.0, 6.0))


# Walks to a point in the yard drawn at random.
func _wander() -> void:
	_target = Vector2(randf_range(yard.position.x, yard.end.x), randf_range(yard.position.y, yard.end.y))
	var way := _target - position
	if absf(way.x) >= absf(way.y):
		_facing = "right" if way.x > 0.0 else "left"
	else:
		_facing = "down" if way.y > 0.0 else "up"
	_walking = true
	_sprite.play("walk_" + _facing)


## Shows the cluck bubble for 1.2 seconds. A SceneTreeTimer needs no node:
## create_timer makes one, and await waits for its timeout. Its second
## argument, false, makes it stop while the game is paused, as the hen does.
func cluck() -> void:
	_clucks += 1
	var this_cluck := _clucks
	_bubble.show()
	_bubble.play(&"cluck")
	_cluck_sound.play()
	await get_tree().create_timer(CLUCK_TIME, false).timeout
	# A SceneTreeTimer has no stop(): a second cluck makes a second timer,
	# and the first one's wait still ends. Only the newest cluck hides the
	# bubble.
	if this_cluck == _clucks:
		_bubble.hide()


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	cluck()
