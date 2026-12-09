# SPDX-License-Identifier: MIT
extends Node3D
## The village behind the title screen, at dusk, seen from a camera that
## circles it slowly. The first time the game runs, it also measures how long
## the GPU takes to draw it, and picks the graphics quality from that.

## The time of day the title shows: half past seven in the evening.
const DUSK := 19.5
## The frames the first run lets go by, while the title settles, before it
## measures...
const SETTLE_FRAMES := 30
## ...and the frames it measures.
const MEASURE_FRAMES := 60

## How fast the camera circles the village, in degrees per second.
@export var turn_speed := 4.0

# Whether the first run's measuring is under way, how many frames it has
# seen, and the GPU time they took, in milliseconds.
var _measuring := false
var _frames := 0
var _gpu_time := 0.0

@onready var _map: Map = $Map
@onready var _pivot: Node3D = $Pivot


func _ready() -> void:
	_map.show_hour(DUSK)
	if Settings.quality == Settings.QUALITY_UNSET:
		_measuring = true
		_measure_gpu(true)


func _exit_tree() -> void:
	# Left before the measuring was done (New Game at once): the next run
	# measures again.
	if _measuring:
		_measure_gpu(false)


func _process(delta: float) -> void:
	_pivot.rotation_degrees.y += turn_speed * delta
	if _measuring:
		_measure()


# Adds up the GPU's time for the frames after the settling ones, then picks
# the quality, applies it and saves it.
func _measure() -> void:
	_frames += 1
	if _frames <= SETTLE_FRAMES:
		return
	_gpu_time += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
	if _frames < SETTLE_FRAMES + MEASURE_FRAMES:
		return
	_measuring = false
	_measure_gpu(false)
	Settings.quality = Map.quality_for(_gpu_time / MEASURE_FRAMES)
	Settings.apply()
	Settings.save_settings()


# Turns the measuring of the screen's draw times on or off: it costs a
# little, so it is only on while needed.
func _measure_gpu(on: bool) -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), on)
