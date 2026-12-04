# SPDX-License-Identifier: MIT
extends Control

const WORLD_SCENE := "res://scenes/world.tscn"
## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

@onready var _menu: MenuButtons = $Menu
@onready var _new_game: Button = $Menu/NewGame
@onready var _options_button: Button = $Menu/Options
@onready var _quit: Button = $Menu/Quit
@onready var _options: OptionsScreen = $Options


func _ready() -> void:
	_new_game.pressed.connect(_on_new_game_pressed)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_options_button.grab_focus)
	_quit.pressed.connect(_on_quit_pressed)
	_menu.focus_first()


func _on_new_game_pressed() -> void:
	# Stop the menu so a second press can't start the game twice.
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(WORLD_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
