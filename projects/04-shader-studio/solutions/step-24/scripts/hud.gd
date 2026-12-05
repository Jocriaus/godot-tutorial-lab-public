# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the lantern's light as a meter,
## and the number of spirits collected.

## How long the meter takes to move to a new value, in seconds.
const METER_TIME := 0.25

@onready var _fill: NinePatchRect = $Strip/Fill
@onready var _count: Label = $Strip/Count


## Moves the meter to show `light` out of `full`.
func show_light(light: int, full: int) -> void:
	var material := _fill.material as ShaderMaterial
	var tween := create_tween()
	tween.tween_property(material, "shader_parameter/progress", float(light) / full, METER_TIME)


## Shows how many spirits are collected, out of how many.
func show_count(collected: int, total: int) -> void:
	_count.text = "%d/%d" % [collected, total]
