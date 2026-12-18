# SPDX-License-Identifier: MIT
class_name PromptHint
extends HBoxContainer
## A button prompt: what to press for an action, then what it does, such as
## a keycap reading "E" and "Deliver". It shows the controller's button
## instead after the player last used a controller, and the new binding
## after the player changes one in Options > Controls. A prompt for one
## player of two shows their own device's binding, whatever was used last.

## The action to show the binding of.
@export var action: StringName = &"interact"
## What the action does, shown after the key or button.
@export var text := "Deliver":
	set(value):
		text = value
		if is_node_ready():
			_text.text = value
## Whose binding it shows: Last Used follows the device the player used last;
## a device number always shows that device's, the keyboard's or that
## controller's, in its own brand.
@export_enum("Last Used:-1", "Keyboard:16", "Controller 1:0", "Controller 2:1",
		"Controller 3:2", "Controller 4:3") var device := -1:
	set(value):
		device = value
		if is_node_ready():
			refresh()

@onready var _key: PanelContainer = $Key
@onready var _key_name: Label = $Key/KeyName
@onready var _glyph: TextureRect = $Glyph
@onready var _text: Label = $Text


func _ready() -> void:
	_text.text = text
	Prompts.changed.connect(refresh)
	refresh()


## Shows the key or the button, for its device or the device the player
## used last: the button's glyph, or its name on the keycap if the atlas has
## no glyph for it. An action with no button falls back to its key.
func refresh() -> void:
	var on_pad := Prompts.using_controller
	# -1 asks for the shown brand, as before.
	var brand := -1
	if device != -1:
		on_pad = device != InputEvent.DEVICE_ID_KEYBOARD and device != InputEvent.DEVICE_ID_MOUSE
		if on_pad:
			brand = Prompts.brand_for(device)
	var glyph: Texture2D = null
	var label := Prompts.key_name(action)
	if on_pad and Prompts.pad_name(action, brand) != "":
		glyph = Prompts.pad_glyph(action, brand)
		label = Prompts.pad_name(action, brand)
	_glyph.texture = glyph
	_glyph.visible = glyph != null
	_key_name.text = label
	_key.visible = glyph == null
