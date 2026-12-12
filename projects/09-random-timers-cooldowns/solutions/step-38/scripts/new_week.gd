# SPDX-License-Identifier: MIT
extends Control
## Between the title and the farm. A new week asks for its seed on the
## on-screen keyboard, with the row of digits: Done opens the farm, Back
## returns to the title. A week loaded with Continue has its seed already
## and goes straight on to the farm, unless it was saved with another
## layout of the outside.

const FARM_SCENE := "res://scenes/farm.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

@onready var _keyboard: OnScreenKeyboard = $Keyboard


func _ready() -> void:
	if Game.seed_text() != "":
		# The seed would deal this week's places into other lots now: the
		# save is refused rather than loaded onto a farm that has moved.
		if not Game.layout_matches():
			Toast.show_message("This week was saved with an older farm. Start a new week.")
			get_tree().change_scene_to_file.call_deferred(TITLE_SCENE)
			return
		# Changing scene from _ready also waits for the end of the frame.
		get_tree().change_scene_to_file.call_deferred(FARM_SCENE)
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
	get_tree().change_scene_to_file.call_deferred(FARM_SCENE)
