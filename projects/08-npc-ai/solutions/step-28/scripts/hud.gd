# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The village's HUD: the time, with the sun or the moon, at the top left; at
## the top right the satchel, full until every letter is delivered, and how
## many times a guard has caught the messenger, and under them a row for
## each letter: who it is for and where to find them now; at the bottom
## right, what interact does where the messenger stands. Under them all, a
## black Fade can darken the whole village.

## How long the screen takes to go black, or to clear, in seconds.
const FADE_TIME := 0.4

## A letter's icon while it is in the satchel, and once it is delivered.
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
@onready var _letters: VBoxContainer = $Letters/List
@onready var _prompt: PanelContainer = $Prompt
@onready var _deliver_hint: PromptHint = $Prompt/Deliver
@onready var _hide_hint: PromptHint = $Prompt/Hide
@onready var _out_hint: PromptHint = $Prompt/ComeOut


## Shows the time of day, in hours: 19.5 shows "19:30", with the moon.
func show_time(hours: float) -> void:
	_time.text = Game.clock_text(hours)
	_sky.texture = sun_icon if Game.is_day(hours) else moon_icon


## Shows the satchel as still holding letters, or every one delivered.
func show_letter(delivered: bool) -> void:
	_letter.texture = letter_done_icon if delivered else letter_icon


## Shows one letter's row: who it is for and where to find them, such as
## "Miller: mill", or "Miller: delivered" with the delivered icon. The first
## call for a person adds their row.
func show_recipient(person: String, where: String, delivered: bool) -> void:
	var row := _letters.get_node_or_null(person) as HBoxContainer
	if row == null:
		row = HBoxContainer.new()
		row.name = person
		row.add_theme_constant_override(&"separation", 2)
		row.add_child(TextureRect.new())
		var label := Label.new()
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(label)
		_letters.add_child(row)
	(row.get_child(0) as TextureRect).texture = letter_done_icon if delivered else letter_icon
	(row.get_child(1) as Label).text = "%s: %s" % [person.capitalize(), "delivered" if delivered else where]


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
