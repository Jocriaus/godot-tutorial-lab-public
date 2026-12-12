# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved. The nearest spirit in reach becomes the
## lantern's target, next_target moves on to another, and the zap action
## fires the lantern at the target.

## Sent when a zap hits a spirit, with the place it hit, in global coordinates.
signal zapped(at: Vector2)

## Walking speed, in pixels per second.
const SPEED := 70.0
## How far the lantern's zap reaches, in pixels.
const REACH := 72.0
## How long a zap takes, in seconds: the zap animation's length.
const ZAP_TIME := 0.3
## Where the raised lantern is, from the lantern-bearer's feet.
const LANTERN_AT := Vector2(0, -22)
## Where a spirit's middle is, from the point on the ground under it.
const SPIRIT_MIDDLE := Vector2(0, -12)
const BOLT_SCENE: PackedScene = preload("res://scenes/bolt.tscn")

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"
## The spirit the lantern is aimed at, or null.
var target: Spirit = null

var _zapping := false
# Set when the hunt is over: the lantern-bearer no longer answers.
var _done := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]
@onready var _glow: Sprite2D = $Glow
@onready var _zap_sound: AudioStreamPlayer = $ZapSound
@onready var _target_sound: AudioStreamPlayer = $TargetSound


func _ready() -> void:
	show_light(Game.light(), Game.MAX_LIGHT)


## Sets the lantern's glow for `light` out of `full`.
func show_light(light: int, full: int) -> void:
	var glow_material := _glow.material as ShaderMaterial
	glow_material.set_shader_parameter(&"strength", float(light) / full)


## The hunt is lost: the lantern-bearer kneels by the dark lantern.
func lantern_out() -> void:
	_finish("lantern_out")


## The hunt is won.
func cheer() -> void:
	_finish("cheer")


func _finish(animation: String) -> void:
	_done = true
	velocity = Vector2.ZERO
	_set_target(null)
	_play(animation)


func _physics_process(_delta: float) -> void:
	if _done:
		return
	_update_target()
	# A zap roots the lantern-bearer to the spot until it is over.
	if _zapping:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	_play(("walk_" if direction != Vector2.ZERO else "idle_") + facing)


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed(&"zap") and not _zapping:
		_zap()
	elif event.is_action_pressed(&"next_target"):
		_next_target()


## The spirits within REACH, nearest first.
func spirits_in_reach() -> Array[Spirit]:
	var in_reach: Array[Spirit] = []
	for node in get_tree().get_nodes_in_group(&"spirits"):
		var spirit := node as Spirit
		if _distance_to(spirit) <= REACH:
			in_reach.append(spirit)
	in_reach.sort_custom(func(a: Spirit, b: Spirit) -> bool:
		return _distance_to(a) < _distance_to(b))
	return in_reach


func _distance_to(spirit: Spirit) -> float:
	return global_position.distance_to(spirit.global_position)


# Keeps the target while it is in reach; otherwise takes the nearest spirit.
func _update_target() -> void:
	var in_reach := spirits_in_reach()
	if not is_instance_valid(target) or target not in in_reach:
		_set_target(in_reach[0] if not in_reach.is_empty() else null)


# Moves the target on to the next nearest spirit, and round to the first.
func _next_target() -> void:
	var in_reach := spirits_in_reach()
	if in_reach.size() < 2:
		return
	_set_target(in_reach[(in_reach.find(target) + 1) % in_reach.size()])


func _set_target(spirit: Spirit) -> void:
	if spirit == target:
		return
	# The old target may have been freed since it was chosen.
	if is_instance_valid(target):
		target.set_targeted(false)
	target = spirit
	if target != null:
		target.set_targeted(true)
		_target_sound.play()


func _zap() -> void:
	_zapping = true
	if is_instance_valid(target):
		facing = _facing_for(target.global_position - global_position)
		var bolt := BOLT_SCENE.instantiate() as Bolt
		get_parent().add_child(bolt)
		var at := target.global_position + SPIRIT_MIDDLE
		bolt.strike(global_position + LANTERN_AT, at)
		target.hit()
		zapped.emit(at)
	_play("zap_" + facing)
	_zap_sound.play()
	await get_tree().create_timer(ZAP_TIME).timeout
	_zapping = false


func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
