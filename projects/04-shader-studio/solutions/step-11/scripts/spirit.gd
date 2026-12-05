# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. It drifts round the place it started, wears an outline while it
## is the lantern's target, flashes white when the zap hits it, and is gone
## after its last hit.

## Sent on the hit that defeats the spirit.
signal defeated(spirit: Spirit)

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3
## Drifting speed, in pixels per second.
const DRIFT_SPEED := 10.0
## How far from home a spirit drifts, in pixels, across and up or down.
const DRIFT_RANGE := Vector2(20, 10)

## How many zaps the spirit takes.
@export var zaps := 1

var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _zaps_left := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hit_sound: AudioStreamPlayer = $HitSound


func _ready() -> void:
	_home = position
	_goal = position
	_zaps_left = zaps
	_set_flash(0.0)
	set_targeted(false)
	_sprite.play(&"drift")


func _physics_process(delta: float) -> void:
	# At its goal, the spirit picks a new one somewhere round its home.
	if position.distance_to(_goal) < 1.0:
		_goal = _home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * DRIFT_RANGE
	position = position.move_toward(_goal, DRIFT_SPEED * delta)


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
		# Out of the group at once, so the next zap looks for another spirit.
		remove_from_group(&"spirits")
		defeated.emit(self)
		await get_tree().create_timer(FLASH_TIME).timeout
		queue_free()


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	_set_flash(1.0)
	# An instance uniform belongs to the sprite, not to the material, and is
	# set through a method. tween_method calls it with each value on the way.
	var tween := create_tween()
	tween.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)


func _set_flash(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"flash", value)
