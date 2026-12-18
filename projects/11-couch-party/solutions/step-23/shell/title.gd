# SPDX-License-Identifier: MIT
extends Control
## The title screen: New Game, Continue, Options, Achievements and Quit.
## New Game and Continue pick a save slot, then open the game's first scene,
## which each game sets in Game Scene in the Inspector. The game's version
## shows in the bottom right corner. The menu sits in a ScrollContainer under
## the logo: with large text its buttons are taller than the screen, and the
## container scrolls to keep the focused one in view (Follow Focus).

## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

## The scene New Game and Continue open.
@export_file("*.tscn") var game_scene := ""

@onready var _menu: MenuButtons = $Scroll/Menu
@onready var _new_game: Button = $Scroll/Menu/NewGame
@onready var _continue: Button = $Scroll/Menu/Continue
@onready var _options_button: Button = $Scroll/Menu/Options
@onready var _achievements_button: Button = $Scroll/Menu/Achievements
@onready var _quit: Button = $Scroll/Menu/Quit
@onready var _options: OptionsScreen = $Options
@onready var _achievements: AchievementsScreen = $AchievementsScreen
@onready var _slot_picker: SlotPicker = $SlotPicker
@onready var _version: Label = $Version

# Whether the slot picker is open for New Game (true) or Continue (false).
var _for_new_game := true


func _ready() -> void:
	_new_game.pressed.connect(_open_slot_picker.bind(true))
	_continue.pressed.connect(_open_slot_picker.bind(false))
	_slot_picker.chosen.connect(_on_slot_chosen)
	_slot_picker.closed.connect(_on_slot_picker_closed)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_menu.focus_last)
	_achievements_button.pressed.connect(_achievements.open)
	_achievements.closed.connect(_menu.focus_last)
	_menu.set_button_shown(_achievements_button, not Achievements.LIST.is_empty())
	_quit.pressed.connect(_on_quit_pressed)
	_menu.set_button_enabled(_continue, Saves.has_any_save())
	_menu.focus_first()
	# Project Settings > Application > Config > Version, for players to quote
	# when they report a bug; nothing for a game without one.
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	_version.text = "v%s" % version if version != "" else ""


func _open_slot_picker(for_new_game: bool) -> void:
	_for_new_game = for_new_game
	_slot_picker.open(for_new_game)


func _on_slot_picker_closed() -> void:
	_menu.focus_last()


func _on_slot_chosen(slot: int, slot_name: String) -> void:
	if _for_new_game:
		Saves.new_run(slot, slot_name)
	elif not Saves.load_run(slot):
		_continue.grab_focus()
		return
	if game_scene == "":
		Toast.show_message("No game scene yet: set Game Scene on Title")
		_on_slot_picker_closed()
		return
	# Stop the menu so a second press can't start the game twice.
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(game_scene)


func _on_quit_pressed() -> void:
	Settings.quit_game()
