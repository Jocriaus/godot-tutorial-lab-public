# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen. For now it shows the fighter's
## health.

@onready var _health: TextureProgressBar = $Strip/Health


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
	for offset: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(2, 0), Vector2(-2, 0), Vector2.ZERO]:
		tween.tween_property(_health, "offset_transform_position", offset, 0.04)
