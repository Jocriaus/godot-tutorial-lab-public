# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title, and any
## buttons the game adds above Return to Title. Put one in the game's scene.
## Its Process Mode is Always, so it keeps working while the
## rest of the game is paused. Save writes the run to its slot through Saves,
## with the saving icon up. While the menu is in the tree a run is being
## played, so Return to Title and closing the window save first. A run
## that is never saved (Saves.NO_SLOT), such as a practice round, has no
## Save button, and nothing is saved on the way out.

const TITLE_SCENE := "res://shell/title.tscn"

## The actions that open and close the menu. A game whose players each have
## actions of their own, such as a second key set's, adds their pause here.
@export var pause_actions: Array[StringName] = [&"pause"]

## A line at the foot of the menu for the game to fill in, such as the
## week's seed; empty shows nothing.
var footer := ""

# True once the window is closing, so a second click on its X waits for the
# first save.
var _closing := false

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _footer: Label = $Dim/Panel/Menu/Footer
@onready var _resume: Button = $Dim/Panel/Menu/Resume
@onready var _options_button: Button = $Dim/Panel/Menu/Options
@onready var _save: Button = $Dim/Panel/Menu/Save
@onready var _return_to_title: Button = $Dim/Panel/Menu/ReturnToTitle
@onready var _options: OptionsScreen = $Options


# While a run is played, the window's X (or Alt+F4) doesn't quit by itself:
# it sends NOTIFICATION_WM_CLOSE_REQUEST, and the menu saves before quitting.
func _enter_tree() -> void:
	get_tree().set_auto_accept_quit(false)


func _exit_tree() -> void:
	get_tree().set_auto_accept_quit(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not _closing:
		_closing = true
		_close_window()


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_menu.focus_last)
	_save.pressed.connect(Saves.autosave)
	Saves.autosaved.connect(_on_autosaved)
	_return_to_title.pressed.connect(_on_return_to_title_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if _is_pause(event):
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


# True if the event presses one of the pause actions.
func _is_pause(event: InputEvent) -> bool:
	for action in pause_actions:
		if event.is_action_pressed(action):
			return true
	return false


## Pauses the game and shows the menu, on Resume every time: Start, then
## the confirm button, goes straight back to the game.
func open() -> void:
	_heading.text = "Paused"
	_footer.text = footer
	_footer.visible = footer != ""
	_menu.set_button_shown(_save, Saves.can_save())
	show()
	get_tree().paused = true
	_menu.focus_first()


## Hides the menu and lets the game run again.
func close() -> void:
	hide()
	get_tree().paused = false


## Adds a button of the game's own above Return to Title, and returns it:
## the game connects its pressed signal, and shows or hides it with
## show_button().
func add_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	_menu.add_button(button, _return_to_title)
	return button


## Shows or hides a button the game added; a hidden one can't take the focus.
func show_button(button: Button, shown: bool) -> void:
	_menu.set_button_shown(button, shown)


# Says in the heading whether the save worked, once the icon is gone.
func _on_autosaved(error: Error) -> void:
	_heading.text = "Saved" if error == OK else "Save failed"


func _on_return_to_title_pressed() -> void:
	await _save_first()
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


# Saves, then quits. A run that is over has its menu disabled (the game
# does that when it shows its end screen): it has nothing to save, and
# quits at once.
func _close_window() -> void:
	if can_process():
		await _save_first()
	Settings.quit_game()


# Hides the menu and saves, with the icon up and the game paused, so
# nothing changes while the save is made.
func _save_first() -> void:
	hide()
	get_tree().paused = true
	await Saves.autosave()
