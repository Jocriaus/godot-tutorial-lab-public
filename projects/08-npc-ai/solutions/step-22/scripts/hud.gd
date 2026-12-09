# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The village's HUD: the time, with the sun or the moon, at the top left; at
## the top right the letter, in the satchel or delivered, and how many times a
## guard has caught the messenger; at the bottom right, what interact does
## where the messenger stands. Under them all, a black Fade can darken the
## whole village.

## How long the screen takes to go black, or to clear, in seconds.
const FADE_TIME := 0.4

## The letter's icon while it is in the satchel, and once it is delivered.
@export var letter_icon: Texture2D
@export var letter_done_icon: Texture2D
## The sky's icon by day and by night.
@export var sun_icon: Texture2D
@export var moon_icon: Texture2D

@onready var _fade: ColorRect = $Fade
@onready var _time: Label = $Clock/Row/Time
@onready var _sky: TextureRect = $Clock/Row/Sky
@onready var _letter: TextureRect = $Status/Row/Letter
@onready var _catches: Label = $Status/Row/Catches
@onready var _prompt: PanelContainer = $Prompt
@onready var _deliver_hint: PromptHint = $Prompt/Deliver
@onready var _hide_hint: PromptHint = $Prompt/Hide
@onready var _out_hint: PromptHint = $Prompt/ComeOut


## Shows the time of day, in hours: 19.5 shows "19:30", with the moon.
func show_time(hours: float) -> void:
	_time.text = Game.clock_text(hours)
	_sky.texture = sun_icon if Game.is_day(hours) else moon_icon


## Shows the letter as still in the satchel, or as delivered.
func show_letter(delivered: bool) -> void:
	_letter.texture = letter_done_icon if delivered else letter_icon


## Shows how many times a guard has caught the messenger.
func show_catches(count: int) -> void:
	_catches.text = str(count)


## Shows what interact does, "Deliver", "Hide" or "Come out", or no prompt
## for "".
func show_prompt(text: String) -> void:
	_prompt.visible = text != ""
	_deliver_hint.visible = text == "Deliver"
	_hide_hint.visible = text == "Hide"
	_out_hint.visible = text == "Come out"


## Turns the screen black, or clears it again. Await it to wait until it has.
func fade(to_black: bool) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0 if to_black else 0.0, FADE_TIME)
	await tween.finished
