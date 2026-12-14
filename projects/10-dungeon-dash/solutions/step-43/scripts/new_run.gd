# SPDX-License-Identifier: MIT
extends Control
## Between the title and the dungeon. A new run asks for its seed on the
## on-screen keyboard, with the row of digits: Done opens the dungeon, Back
## returns to the title. A run loaded with Continue has its seed already and
## goes straight on to the dungeon.

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

@onready var _keyboard: OnScreenKeyboard = $Keyboard


func _ready() -> void:
	if Game.seed_text() != "":
		# Changing scene from _ready waits for the end of the frame.
		get_tree().change_scene_to_file.call_deferred(DUNGEON_SCENE)
		return
	_keyboard.open("Type a seed", "", true, Game.SEED_LENGTH)
	var typed: Variant = await _keyboard.answered
	# The keyboard is still handling the key that answered, and a scene
	# change takes this scene out of the tree at once: it waits for the end
	# of the frame.
	if typed == null:
		get_tree().change_scene_to_file.call_deferred(TITLE_SCENE)
		return
	Game.set_seed_text(typed)
	get_tree().change_scene_to_file.call_deferred(DUNGEON_SCENE)
