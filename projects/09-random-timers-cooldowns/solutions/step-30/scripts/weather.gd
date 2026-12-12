# SPDX-License-Identifier: MIT
extends Node2D
## The day's rain or snow, falling over the screen while the farmer is
## outside: one 64 px cell of weather.png tiled over the screen, its four
## frames played in turn. It is drawn in the world, above the map, so the
## day's light tints it too; the HUD's layer stays on top.

const CELL := 64
const FRAMES := 4
## Each falling kind's row on weather.png and how long a frame lasts.
const FALLS := {"rain": [0, 0.08], "snow": [1, 0.2]}

## False inside a building: no weather there. The Farm sets it.
var outdoors := true:
	set(value):
		outdoors = value
		_start()

var _row := 0
var _frame_time := 0.1
var _frame := 0
var _time := 0.0

@onready var _fall: TextureRect = $Fall
@onready var _cell: AtlasTexture = _fall.texture
@onready var _sound: AudioStreamPlayer = $RainSound


func _ready() -> void:
	Game.day_started.connect(_start.unbind(1))
	_start()


# Shows today's fall, if any, and plays the rain's sound.
func _start() -> void:
	if not is_node_ready():
		return
	var kind := Game.weather()
	visible = outdoors and FALLS.has(kind)
	if visible:
		_row = FALLS[kind][0]
		_frame_time = FALLS[kind][1]
		_show_frame()
	if visible and kind == "rain":
		if not _sound.playing:
			_sound.play()
	else:
		_sound.stop()


func _process(delta: float) -> void:
	if not visible:
		return
	# Over the screen wherever the camera is, even where it stops at the
	# map's edges.
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		position = camera.get_screen_center_position() - get_viewport().get_visible_rect().size / 2
	_time += delta
	if _time >= _frame_time:
		_time -= _frame_time
		_frame = (_frame + 1) % FRAMES
		_show_frame()


# Moves the AtlasTexture's region to this frame's cell; the TextureRect
# tiles that cell, not the whole sheet.
func _show_frame() -> void:
	_cell.region = Rect2(_frame * CELL, _row * CELL, CELL, CELL)
