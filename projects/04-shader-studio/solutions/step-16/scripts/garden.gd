# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. It blows a gust of wind through the reeds every few
## seconds, and keeps the HUD's light meter and spirit count up to date.

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

# How many wisps have been collected since the garden opened.
var _wisps := 0

@onready var _hud: Hud = $Hud
@onready var _actors: Node2D = $Field/Actors


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(_wisps, Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	_blow()


func _on_actor_added(actor: Node) -> void:
	if actor is Wisp:
		(actor as Wisp).collected.connect(_on_wisp_collected)


func _on_wisp_collected(_wisp: Wisp) -> void:
	_wisps += 1
	_hud.show_count(_wisps, Game.SPIRITS)


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)
