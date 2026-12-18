# SPDX-License-Identifier: MIT
class_name PromptHint
extends HBoxContainer
## A button prompt: what to press for an action, then what it does, such as
## a keycap reading "E" and "Deliver". It shows the controller's button
## instead after the player last used a controller, and the new binding
## after the player changes one in Options > Controls. A prompt for one
## player of several shows their own device's binding, whatever was used
## last: a controller's button, the keyboard's key, or key set B's.

## Key set B's device number: the keyboard's right-hand keys, for a second
## player, after the keyboard's own 16.
const KEY_SET_B := 17
## Key set B's actions are the plain ones with this in front, such as
## b_action for action.
const KEY_SET_B_PREFIX := "b_"

## The action to show the binding of.
@export var action: StringName = &"interact"
## What the action does, shown after the key or button. Empty shows the key
## or button alone.
@export var text := "Deliver":
	set(value):
		text = value
		if is_node_ready():
			_show_text()
## Whose binding it shows: Last Used follows the device the player used last;
## a device number always shows that device's: the keyboard's, key set B's,
## or that controller's, in its own brand.
@export_enum("Last Used:-1", "Keyboard:16", "Key Set B:17", "Controller 1:0",
		"Controller 2:1", "Controller 3:2", "Controller 4:3") var device := -1:
	set(value):
		device = value
		if is_node_ready():
			refresh()

@onready var _key: PanelContainer = $Key
@onready var _key_name: Label = $Key/KeyName
@onready var _glyph: TextureRect = $Glyph
@onready var _text: Label = $Text


func _ready() -> void:
	_show_text()
	Prompts.changed.connect(refresh)
	refresh()


# An empty text hides its label, so no gap is left after the key. (An empty
# Label also keeps the height of the largest font it has had.)
func _show_text() -> void:
	_text.text = text
	_text.visible = not text.is_empty()


## Shows the key or the button, for its device or the device the player
## used last: the button's glyph, or its name on the keycap if the atlas has
## no glyph for it. An action with no button falls back to its key.
func refresh() -> void:
	var on_pad := Prompts.using_controller
	# -1 asks for the shown brand, as before.
	var brand := -1
	# Key set B shows its own action's key.
	var shown := action
	if device != -1:
		# Controllers count from 0; the keyboard is 16 and key set B 17.
		on_pad = device >= 0 and device < InputEvent.DEVICE_ID_KEYBOARD
		if on_pad:
			brand = Prompts.brand_for(device)
		elif device == KEY_SET_B and InputMap.has_action(KEY_SET_B_PREFIX + action):
			shown = StringName(KEY_SET_B_PREFIX + action)
	var glyph: Texture2D = null
	var label := Prompts.key_name(shown)
	if on_pad and Prompts.pad_name(shown, brand) != "":
		glyph = Prompts.pad_glyph(shown, brand)
		label = Prompts.pad_name(shown, brand)
	_glyph.texture = glyph
	_glyph.visible = glyph != null
	_key_name.text = label
	_key.visible = glyph == null
