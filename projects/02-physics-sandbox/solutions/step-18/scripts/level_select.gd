# SPDX-License-Identifier: MIT
extends Control
## The level select, which New Game and Continue open: a row for every level
## in Game.levels, with the stars and fewest shots it was cleared in. Levels
## open in order, up to Game.unlocked(). Up and down move through the open
## levels and Back, wrapping round; Back, or cancel, returns to the title.

const ROW_SCENE: PackedScene = preload("res://scenes/level_row.tscn")
const PLAY_SCENE := "res://scenes/play.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

@onready var _list: VBoxContainer = $Panel/List
@onready var _back: Button = $Panel/List/Back
@onready var _move_sound: AudioStreamPlayer = $MoveSound


func _ready() -> void:
	var buttons: Array[Button] = []
	for i in Game.levels.size():
		var number := i + 1
		var row := ROW_SCENE.instantiate() as LevelRow
		row.name = "Level%d" % number
		_list.add_child(row)
		_list.move_child(row, _back.get_index())
		var open := number <= Game.unlocked()
		row.show_level(number, Game.levels[i], Game.best_shots(number), open)
		row.chosen.connect(_on_level_chosen)
		if open:
			buttons.append(row.button)
	buttons.append(_back)
	_link_focus(buttons)
	_back.pressed.connect(_on_back_pressed)
	# Start on the level played last, if it's open, or on level 1.
	buttons[clampi(Game.current, 1, buttons.size() - 1) - 1].grab_focus()
	for button in buttons:
		button.focus_entered.connect(_move_sound.play)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()


# Down goes to the next button and up to the one before, round from Back to
# the first level and back again. The locked levels aren't in the list, so
# the focus never lands on them.
func _link_focus(buttons: Array[Button]) -> void:
	for i in buttons.size():
		var button := buttons[i]
		var next := buttons[(i + 1) % buttons.size()]
		var previous := buttons[i - 1]
		button.focus_neighbor_bottom = button.get_path_to(next)
		button.focus_neighbor_top = button.get_path_to(previous)
		button.focus_next = button.focus_neighbor_bottom
		button.focus_previous = button.focus_neighbor_top


func _on_level_chosen(number: int) -> void:
	Game.current = number
	get_tree().change_scene_to_file(PLAY_SCENE)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(TITLE_SCENE)
