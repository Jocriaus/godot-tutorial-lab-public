# SPDX-License-Identifier: MIT
extends CanvasLayer
## The frames-per-second counter, in the top right corner of every screen
## while Options > Show FPS is on. An autoload, reached as FpsCounter.

## Seconds between two updates of the number.
const REFRESH := 0.5

var _since_refresh := 0.0

@onready var _label: Label = $Label


func _ready() -> void:
	# Keep counting while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.applied.connect(_on_settings_applied)
	_on_settings_applied()


func _process(delta: float) -> void:
	if not visible:
		return
	_since_refresh += delta
	if _since_refresh >= REFRESH:
		_since_refresh = 0.0
		_label.text = "%d FPS" % Engine.get_frames_per_second()


func _on_settings_applied() -> void:
	visible = Settings.show_fps
