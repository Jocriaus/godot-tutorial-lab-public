# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. It says which save slot it plays in, and blows a gust of
## wind through the reeds every few seconds.

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_blow()


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)
