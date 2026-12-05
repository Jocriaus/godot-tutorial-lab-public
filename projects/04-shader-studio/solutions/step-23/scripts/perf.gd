# SPDX-License-Identifier: MIT
class_name Perf
extends CanvasLayer
## A readout of how fast the game is running: frames per second, the time
## one frame takes, and the graphics options in use. Options > Show FPS
## switches it on.

## How often the numbers change, in seconds: any faster is hard to read.
const EVERY := 0.5

var _frames := 0
var _since := 0.0

@onready var _text: Label = $Text


func _ready() -> void:
	Settings.applied.connect(_show_or_hide)
	_show_or_hide()


func _process(delta: float) -> void:
	_frames += 1
	_since += delta
	if _since < EVERY:
		return
	# The average over the last half second: frames a second, and the
	# thousandths of a second each one took.
	_text.text = "%d FPS  %.1f ms\n%s, V-Sync %s" % [
			roundi(_frames / _since), 1000.0 * _since / _frames, Settings.preset(), Settings.vsync]
	_frames = 0
	_since = 0.0


func _show_or_hide() -> void:
	visible = Settings.show_fps
	set_process(visible)
