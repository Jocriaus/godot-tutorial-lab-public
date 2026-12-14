# SPDX-License-Identifier: MIT
class_name PromptHint
extends HBoxContainer
## A button prompt: what to press for an action, then what it does, such as
## a keycap reading "E" and "Deliver". It shows the controller's button
## instead after the player last used a controller, and the new binding
## after the player changes one in Options > Controls.

## The action to show the binding of.
@export var action: StringName = &"interact"
## What the action does, shown after the key or button.
@export var text := "Deliver"

@onready var _key: PanelContainer = $Key
@onready var _key_name: Label = $Key/KeyName
@onready var _glyph: TextureRect = $Glyph
@onready var _text: Label = $Text


func _ready() -> void:
	_text.text = text
	Prompts.changed.connect(refresh)
	refresh()


## Shows the key or the button, for the device the player used last: the
## button's glyph, or its name on the keycap if the atlas has no glyph for
## it. An action with no button falls back to its key.
func refresh() -> void:
	var glyph: Texture2D = null
	var label := Prompts.key_name(action)
	if Prompts.using_controller and Prompts.pad_name(action) != "":
		glyph = Prompts.pad_glyph(action)
		label = Prompts.pad_name(action)
	_glyph.texture = glyph
	_glyph.visible = glyph != null
	_key_name.text = label
	_key.visible = glyph == null
