# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: for now the clock.

@onready var _time: Label = $Clock/Row/Time


# Every frame, the clock shows the time Game keeps. The HUD pauses with the
# game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
