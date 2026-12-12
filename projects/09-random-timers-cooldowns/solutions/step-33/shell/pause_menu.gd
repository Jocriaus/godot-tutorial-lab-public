# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title. Put one in the
## game's scene. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused. Save writes the run to its slot through Saves,
## with the saving icon up.

const TITLE_SCENE := "res://shell/title.tscn"

## A line at the foot of the menu for the game to fill in, such as the
## week's seed; empty shows nothing.
var footer := ""

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _footer: Label = $Dim/Panel/Menu/Footer
@onready var _resume: Button = $Dim/Panel/Menu/Resume
@onready var _options_button: Button = $Dim/Panel/Menu/Options
@onready var _save: Button = $Dim/Panel/Menu/Save
@onready var _return_to_title: Button = $Dim/Panel/Menu/ReturnToTitle
@onready var _options: OptionsScreen = $Options


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_menu.focus_last)
	_save.pressed.connect(Saves.autosave)
	Saves.autosaved.connect(_on_autosaved)
	_return_to_title.pressed.connect(_on_return_to_title_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if visible:
			close()
		# Already paused by something else, such as the end screen: Resume
		# would set the game running behind it, so the menu stays shut.
		elif not get_tree().paused:
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Pauses the game and shows the menu, on Resume every time: Start, then
## the confirm button, goes straight back to the game.
func open() -> void:
	_heading.text = "Paused"
	_footer.text = footer
	_footer.visible = footer != ""
	show()
	get_tree().paused = true
	_menu.focus_first()


## Hides the menu and lets the game run again.
func close() -> void:
	hide()
	get_tree().paused = false


# Says in the heading whether the save worked, once the icon is gone.
func _on_autosaved(error: Error) -> void:
	_heading.text = "Saved" if error == OK else "Save failed"


func _on_return_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
