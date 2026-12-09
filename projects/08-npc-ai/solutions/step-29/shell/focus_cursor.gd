# SPDX-License-Identifier: MIT
extends CanvasLayer
## The focus cursor: a pointing hand beside whatever has the focus, in every
## menu of the game. It hears the viewport's gui_focus_changed, so no menu
## has to tell it anything. It slides to each new control, with a tick when
## the player moved the focus. The hand shows while the keyboard or a
## controller drives the game, and then the mouse pointer hides; moving the
## mouse brings the pointer back and hides the hand. A control in the group
## no_cursor shows its own focus, and the hand leaves it alone.

## How quickly the hand catches up with the focus: the larger, the quicker.
const SPEED := 20.0
## The hand's fingertip, from the top left of its picture.
const TIP := Vector2(13, 8)
## How far the fingertip reaches into the control, in pixels.
const REACH := 2.0
## The actions that move the focus.
const STEERS: Array[StringName] = [
	&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev",
]

## The control the hand points at: the last one to take the focus.
var target: Control = null
## True while the mouse is the last thing the player used.
var mouse_in_use := false

# The frame in which the player last steered the focus, with a direction or
# the mouse. A focus change in that frame ticks; one made by a menu opening
# or closing doesn't, as its button already made a sound.
var _steered_frame := -1

@onready var _hand: AnimatedSprite2D = $Hand
@onready var _tick: AudioStreamPlayer = $Tick


func _ready() -> void:
	# Shown in the editor, hidden in the game until something has the focus.
	_hand.hide()
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	# The window hears every input before any node does, even a key press a
	# menu keeps for itself.
	get_tree().root.window_input.connect(_on_window_input)


func _process(delta: float) -> void:
	# A control that hides or leaves the tree loses the focus without a
	# signal, so the hand checks every frame.
	var shown := not mouse_in_use and is_instance_valid(target) and target.has_focus()
	if not shown or not target.is_visible_in_tree() or target.is_in_group(&"no_cursor"):
		_hand.hide()
		return
	var goal := _goal(target)
	if _hand.visible:
		_hand.position = _hand.position.lerp(goal, 1.0 - exp(-SPEED * delta))
	else:
		_hand.position = goal
		_hand.show()


func _on_focus_changed(control: Control) -> void:
	target = control
	if Engine.get_process_frames() == _steered_frame:
		_tick.play()


func _on_window_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		_use_mouse(true)
		if event is InputEventMouseMotion:
			_steered_frame = Engine.get_process_frames()
		return
	# A key, a controller button, a stick pushed past halfway.
	if not event.is_pressed():
		return
	_use_mouse(false)
	for action in STEERS:
		if event.is_action_pressed(action, true):
			_steered_frame = Engine.get_process_frames()


func _use_mouse(on: bool) -> void:
	mouse_in_use = on
	var mode := Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


# Where the hand's picture goes, so that its fingertip touches the middle of
# the control's left side. The transform with the canvas counts the
# control's CanvasLayer offset (and a camera), which get_global_rect() leaves
# out, so the hand finds the control from its own layer.
func _goal(control: Control) -> Vector2:
	var to_screen := control.get_global_transform_with_canvas()
	var left_middle := to_screen * Vector2(0.0, control.size.y / 2.0)
	return left_middle + Vector2(REACH, 0.0) - TIP
