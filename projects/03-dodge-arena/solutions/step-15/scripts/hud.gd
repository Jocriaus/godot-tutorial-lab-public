# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the fighter's health, and whether
## the dodge is ready.

## The dodge pip's two pictures.
@export var dodge_ready: Texture2D
@export var dodge_cooling: Texture2D

@onready var _health: TextureProgressBar = $Strip/Health
@onready var _dodge_pip: TextureRect = $Strip/DodgePip


func _ready() -> void:
	_health.max_value = Game.MAX_HEALTH
	_health.value = Game.health()
	# New in 4.7: a Control can be drawn away from where its layout puts it.
	_health.offset_transform_enabled = true


## Shows the fighter's health. If it went down, the bar shakes.
func set_health(health: int) -> void:
	var lost := health < _health.value
	_health.value = health
	if lost:
		_shake()


# Four quick steps left and right, then back to rest.
func _shake() -> void:
	var tween := create_tween()
	for shift: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(2, 0), Vector2(-2, 0), Vector2.ZERO]:
		tween.tween_property(_health, "offset_transform_position", shift, 0.04)


## Shows the dodge pip lit (ready) or grey (cooling down).
func set_dodge_ready(is_ready: bool) -> void:
	_dodge_pip.texture = dodge_ready if is_ready else dodge_cooling
