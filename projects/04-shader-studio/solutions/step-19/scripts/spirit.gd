# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. Its kind says how it looks, how many zaps it takes and how it
## moves. It wears an outline while it is the lantern's target, flashes white
## when the zap hits it, and on its last hit dissolves and leaves a wisp to
## collect.

## Sent on the hit that defeats the spirit.
signal defeated(spirit: Spirit)
## Sent when the spirit touches the lantern-bearer.
signal touched(spirit: Spirit)

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3
## How far from home a spirit drifts, in pixels, across and up or down.
const DRIFT_RANGE := Vector2(20, 10)
## How long a defeated spirit takes to dissolve, in seconds.
const DISSOLVE_TIME := 0.6
## How close the lantern-bearer comes before a circling spirit takes notice.
const NOTICE := 72.0
## A circling spirit's distance from the lantern-bearer, and how long it
## circles and then darts in, in seconds.
const CIRCLE_RADIUS := 44.0
const CIRCLE_TIME := 2.4
const DART_TIME := 0.7
## How close the lantern-bearer comes before a hiding spirit shows itself.
const WAKE := 56.0
## How far a spirit springs back after touching the lantern-bearer.
const SPRING_BACK := 30.0
const WISP_SCENE: PackedScene = preload("res://scenes/wisp.tscn")

## What kind of spirit this is. With none, it is a drifting one.
@export var kind: SpiritKind
## How many zaps the spirit takes. Its kind, if it has one, sets this.
@export var zaps := 1

## The spirit's number in the hunt, which its wisp carries on. -1 if it
## isn't one of the hunt's.
var number := -1

var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _zaps_left := 0
var _speed := 10.0
var _behaviour := SpiritKind.Behaviour.DRIFT
var _hidden := false
var _clock := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _dissolve_sound: AudioStreamPlayer = $DissolveSound


func _ready() -> void:
	if kind != null:
		_sprite.sprite_frames = kind.frames
		zaps = kind.zaps
		_speed = kind.speed
		_behaviour = kind.behaviour
	_home = position
	_goal = position
	_zaps_left = zaps
	_set_flash(0.0)
	_set_dissolve(0.0)
	set_targeted(false)
	_sprite.play(&"drift")
	body_entered.connect(_on_body_entered)
	if _behaviour == SpiritKind.Behaviour.HIDE:
		_hide_away()


func _physics_process(delta: float) -> void:
	if not is_active():
		return
	var bearer := get_tree().get_first_node_in_group(&"bearer") as Node2D
	match _behaviour:
		SpiritKind.Behaviour.CIRCLE when bearer != null:
			_circle(bearer, delta)
		SpiritKind.Behaviour.HIDE when bearer != null:
			_lurk(bearer, delta)
		_:
			_drift(delta)


## Whether the spirit can still be zapped.
func is_active() -> bool:
	return _zaps_left > 0


## Shows or hides the outline that marks the lantern's target.
func set_targeted(on: bool) -> void:
	_sprite.set_instance_shader_parameter(&"outline_on", 1.0 if on else 0.0)


## One zap from the lantern: a flash, and on the last one the spirit goes.
func hit() -> void:
	if not is_active():
		return
	_zaps_left -= 1
	flash()
	_hit_sound.play()
	if _zaps_left == 0:
		_dissolve_away()


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	_set_flash(1.0)
	# An instance uniform belongs to the sprite, not to the material, and is
	# set through a method. tween_method calls it with each value on the way.
	var tween := create_tween()
	tween.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)


# At its goal, the spirit picks a new one somewhere round its home.
func _drift(delta: float) -> void:
	if position.distance_to(_goal) < 1.0:
		_goal = _home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * DRIFT_RANGE
	position = position.move_toward(_goal, _speed * delta)


# Round the lantern-bearer at a distance for a while, then straight at them.
func _circle(bearer: Node2D, delta: float) -> void:
	if global_position.distance_to(bearer.global_position) > NOTICE:
		_drift(delta)
		return
	_clock += delta
	if fmod(_clock, CIRCLE_TIME + DART_TIME) < CIRCLE_TIME:
		# A point on a ring round the lantern-bearer, which moves round it.
		var on_ring := bearer.global_position + Vector2.from_angle(_clock * 1.3) * CIRCLE_RADIUS
		global_position = global_position.move_toward(on_ring, _speed * delta)
	else:
		global_position = global_position.move_toward(bearer.global_position, _speed * 2.0 * delta)
	_home = position
	_goal = position


# Hidden until the lantern-bearer is near; after that, a slow chase.
func _lurk(bearer: Node2D, delta: float) -> void:
	if _hidden:
		if global_position.distance_to(bearer.global_position) <= WAKE:
			_appear()
		return
	global_position = global_position.move_toward(bearer.global_position, _speed * delta)


# Fully dissolved, with no shadow, out of the lantern's reach and harmless.
func _hide_away() -> void:
	_hidden = true
	_set_dissolve(1.0)
	_shadow.hide()
	remove_from_group(&"spirits")
	set_deferred(&"monitoring", false)


# The dissolve run backwards: the spirit forms out of nothing.
func _appear() -> void:
	_hidden = false
	_shadow.show()
	add_to_group(&"spirits")
	monitoring = true
	var tween := create_tween()
	tween.tween_method(_set_dissolve, 1.0, 0.0, DISSOLVE_TIME)


# Dissolves the spirit, leaves a wisp where it was, and frees it.
func _dissolve_away() -> void:
	# Out of the group at once, so the lantern looks for another target.
	remove_from_group(&"spirits")
	defeated.emit(self)
	# Each frame of the animation would read a different patch of noise.
	_sprite.pause()
	_dissolve_sound.play()
	var tween := create_tween()
	tween.tween_method(_set_dissolve, 0.0, 1.0, DISSOLVE_TIME)
	await tween.finished
	var wisp := WISP_SCENE.instantiate() as Wisp
	wisp.number = number
	wisp.position = position
	get_parent().add_child(wisp)
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is not Bearer or not is_active():
		return
	touched.emit(self)
	# Spring back, so that staying close doesn't count as touch after touch.
	var away := (global_position - body.global_position).normalized()
	if away == Vector2.ZERO:
		away = Vector2.UP
	global_position += away * SPRING_BACK
	_home = position
	_goal = position
	_clock = 0.0


func _set_flash(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"flash", value)


func _set_dissolve(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"dissolve", value)
