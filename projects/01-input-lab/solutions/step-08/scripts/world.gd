# SPDX-License-Identifier: MIT
extends Node2D

const ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"move_up", &"move_down", &"interact", &"pause",
]

@onready var _action_label: Label = $ActionLabel
@onready var _courier: CharacterBody2D = $Courier
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])


func _process(_delta: float) -> void:
	var pressed := PackedStringArray()
	for action in ACTIONS:
		if Input.is_action_pressed(action):
			pressed.append(action)
	if pressed.is_empty():
		_action_label.text = "Press a key or a button"
	else:
		_action_label.text = ", ".join(pressed)


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	_pause_menu.show_saved(Game.save_run() == OK)
