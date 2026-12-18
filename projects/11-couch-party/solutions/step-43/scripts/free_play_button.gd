# SPDX-License-Identifier: MIT
extends Button
## Free Play on the title: starts a run that is never saved, so practice
## can't save over a party in a slot, and opens the join screen for Free
## Play, whose Start opens Free Play instead of the park.

## How long the title takes to fade to black, as it does for New Game.
const FADE_TIME := 0.25

## The join screen for Free Play.
@export_file("*.tscn") var join_scene := "res://scenes/free_play_join.tscn"


func _ready() -> void:
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	# One press only.
	disabled = true
	Saves.new_run(Saves.NO_SLOT)
	# A change of scene takes the title out of the tree at once, which would
	# stop the menu's confirm sound before it starts: the title fades first.
	var fade := create_tween()
	fade.tween_property(owner, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(join_scene)
