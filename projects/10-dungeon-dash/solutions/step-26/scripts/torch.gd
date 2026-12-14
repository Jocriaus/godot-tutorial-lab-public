# SPDX-License-Identifier: MIT
extends Node3D
## A fire, on a wall torch or a brazier: a burning picture and a warm light
## that flickers. The light's energy wanders round the energy it was given,
## never more than `flicker` of it above or below.

## How far the light's energy may wander, as a share of its own: 0.25 is up
## to a quarter brighter or dimmer.
@export_range(0.0, 1.0) var flicker := 0.25
## How fast the flicker wanders: higher is a nervous flame, lower a calm one.
@export var speed := 6.0

var _base_energy := 1.0
var _time := 0.0
var _noise := FastNoiseLite.new()

@onready var _light: OmniLight3D = $Light


func _ready() -> void:
	_base_energy = _light.light_energy
	# Every fire its own noise, so fires side by side don't pulse together.
	_noise.seed = randi()
	# The noise starts at Frequency 0.01, made for big maps: it rises or falls
	# about once in every hundred units. At 1.0 it does so about once a unit,
	# and _time grows by `speed` units a second.
	_noise.frequency = 1.0


func _process(delta: float) -> void:
	_time += delta * speed
	# Noise gives -1 to 1 and changes smoothly, so the light drifts instead
	# of jumping from one random value to the next.
	var wander := clampf(_noise.get_noise_1d(_time), -1.0, 1.0)
	_light.light_energy = _base_energy * (1.0 + flicker * wander)
