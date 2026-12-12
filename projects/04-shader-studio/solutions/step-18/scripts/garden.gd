# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. It blows a gust of wind through the reeds every few
## seconds, keeps the HUD's light meter and spirit count up to date, and tells
## the darkness where the lantern is and how far its light reaches, and
## sends a ripple out from every zap that hits.

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0
## How far the lantern lights the garden, in pixels: with no light left, and
## what each point of light adds.
const DARK_RADIUS := 36.0
const RADIUS_PER_LIGHT := 14.0
## Where the lantern's light is centred, from the lantern-bearer's feet.
const LIGHT_AT := Vector2(0, -10)
## How long a zap's ripple takes to spread, in seconds.
const RIPPLE_TIME := 0.4

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

# How many wisps have been collected since the garden opened.
var _wisps := 0

# The ripple's tween while its ring spreads, so the next zap can stop it.
var _ripple_tween: Tween

@onready var _hud: Hud = $Hud
@onready var _actors: Node2D = $Field/Actors
@onready var _bearer: Bearer = $Field/Actors/Bearer
@onready var _darkness: ColorRect = $Darkness
@onready var _ripple: ColorRect = $Ripple


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(_wisps, Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	# The darkness is hidden in the editor, where it would cover the garden.
	_darkness.show()
	_set_darkness(&"radius", light_radius(Game.light()))
	_bearer.zapped.connect(_on_bearer_zapped)
	_blow()


func _process(_delta: float) -> void:
	# The rect starts at the screen's top left corner and nothing scrolls, so
	# a position in the garden is also a position in the rect.
	_set_darkness(&"light_at", _bearer.global_position + LIGHT_AT)


## How far the lantern lights the garden with this much light left.
func light_radius(light: int) -> float:
	return DARK_RADIUS + RADIUS_PER_LIGHT * light


func _set_darkness(uniform: StringName, value: Variant) -> void:
	(_darkness.material as ShaderMaterial).set_shader_parameter(uniform, value)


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


# A ring spreads from where the zap hit. The ripple's rect only shows while
# its ring is moving: a shader that reads the screen costs time even when it
# changes nothing.
func _on_bearer_zapped(at: Vector2) -> void:
	var ripple_material := _ripple.material as ShaderMaterial
	ripple_material.set_shader_parameter(&"center", at)
	ripple_material.set_shader_parameter(&"progress", 0.0)
	_ripple.show()
	# A zap while a ring still spreads starts a new ring: stop the last tween,
	# or it would hide the new ring when it ends.
	if _ripple_tween != null:
		_ripple_tween.kill()
	_ripple_tween = create_tween()
	_ripple_tween.tween_property(ripple_material, "shader_parameter/progress", 1.0, RIPPLE_TIME)
	_ripple_tween.tween_callback(_ripple.hide)
