# SPDX-License-Identifier: MIT
class_name AiView
extends CanvasLayer
## The AI view's labels: over every guard and villager out of doors, what
## they are thinking, from their own thinking(). The layer is drawn at half
## the HUD's scale, so each pixel of the course font covers two of the
## screen's in a 1280 × 720 window: small enough for a crowd, and sharp.
## (A Label3D would follow them by itself, but in 4.7.2 it leaves out the
## font's letters one pixel wide: i, l and the full stop.)

## How high over someone's feet their label sits, in metres: above the
## emotes.
const HEIGHT := 3.25

# Each person's label, made the first time it is needed.
var _labels: Dictionary[Node3D, Label] = {}

@onready var _holder: Control = $Labels


func _ready() -> void:
	Events.ai_shown.connect(_on_ai_shown)


func _on_ai_shown(shown: bool) -> void:
	visible = shown


# While the view is on, each label follows its person across the screen.
func _process(_delta: float) -> void:
	if not visible:
		return
	var camera := get_viewport().get_camera_3d()
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		_place(guard, guard.thinking(), camera)
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		_place(villager, villager.thinking(), camera)


# Puts a person's label over their head, centred, or hides it while they
# are indoors or behind the camera.
func _place(person: Node3D, thought: String, camera: Camera3D) -> void:
	var label: Label = _labels.get(person)
	if label == null:
		label = Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_holder.add_child(label)
		_labels[person] = label
	var head := person.global_position + Vector3.UP * HEIGHT
	label.visible = person.is_visible_in_tree() and not camera.is_position_behind(head)
	if not label.visible:
		return
	label.text = thought
	label.reset_size()
	# The camera gives a point on the HUD's 320 × 180 screen. This layer is
	# drawn at half that scale, so its points are twice as far apart.
	var at := camera.unproject_position(head) / scale
	label.position = (at - Vector2(label.size.x / 2.0, label.size.y)).round()
