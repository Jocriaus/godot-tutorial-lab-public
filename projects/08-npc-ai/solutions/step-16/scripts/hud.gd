# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The village's HUD: the time at the top left and, at the bottom right, what
## interact does where the messenger stands.

@onready var _time: Label = $Clock/Row/Time
@onready var _prompt: PanelContainer = $Prompt
@onready var _hide_hint: PromptHint = $Prompt/Hide
@onready var _out_hint: PromptHint = $Prompt/ComeOut


## Shows the time of day, in hours: 19.5 shows "19:30".
func show_time(hours: float) -> void:
	_time.text = Game.clock_text(hours)


## Shows what interact does, "Hide" or "Come out", or no prompt for "".
func show_prompt(text: String) -> void:
	_prompt.visible = text != ""
	_hide_hint.visible = text == "Hide"
	_out_hint.visible = text == "Come out"
