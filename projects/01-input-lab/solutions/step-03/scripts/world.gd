# SPDX-License-Identifier: MIT
extends Node2D

const ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"move_up", &"move_down", &"interact", &"pause",
]

@onready var _action_label: Label = $ActionLabel


func _ready() -> void:
	print("Input Lab ready")


func _process(_delta: float) -> void:
	var pressed := PackedStringArray()
	for action in ACTIONS:
		if Input.is_action_pressed(action):
			pressed.append(action)
	if pressed.is_empty():
		_action_label.text = "Press a key or a button"
	else:
		_action_label.text = ", ".join(pressed)
