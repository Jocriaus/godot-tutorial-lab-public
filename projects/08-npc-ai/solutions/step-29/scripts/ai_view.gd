# SPDX-License-Identifier: MIT
class_name AiView
extends CanvasLayer
## The AI view's labels: over every guard and villager out of doors, what
## they are thinking, from their own thinking(); and in the bottom-left
## corner, the GPU, the graphics quality, the frames a second and the GPU's
## time for each frame. The layer is drawn at half the HUD's scale, so each
## pixel of the course font covers two of the screen's in a 1280 × 720
## window: small enough for a crowd, and sharp.
## (A Label3D would follow them by itself, but in 4.7.2 it leaves out the
## font's letters one pixel wide: i, l and the full stop.)

## How high over someone's feet their label sits, in metres: above the
## emotes.
const HEIGHT := 3.25
## How often the corner's numbers change, in seconds: often enough to follow
## and slowly enough to read.
const STATS_TIME := 0.5
## How far the corner's text sits from the screen's edges, in this layer's
## pixels.
const MARGIN := 6.0

# Each person's label, made the first time it is needed.
var _labels: Dictionary[Node3D, Label] = {}
# The frames since the corner last changed, how long they took, and the GPU's
# time for them, in milliseconds.
var _frames := 0
var _since_stats := 0.0
var _gpu_time := 0.0

@onready var _holder: Control = $Labels
@onready var _stats: Label = $Stats


func _ready() -> void:
	Events.ai_shown.connect(_on_ai_shown)


func _exit_tree() -> void:
	if visible:
		_measure_gpu(false)


func _on_ai_shown(shown: bool) -> void:
	visible = shown
	# Godot measures the GPU's time only when asked to: it costs a little.
	_measure_gpu(shown)
	_frames = 0
	_since_stats = 0.0
	_gpu_time = 0.0


# While the view is on, each label follows its person across the screen.
func _process(delta: float) -> void:
	if not visible:
		return
	var camera := get_viewport().get_camera_3d()
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		_place(guard, guard.thinking(), camera)
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		_place(villager, villager.thinking(), camera)
	_count_frame(delta)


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


# Adds up the frame's GPU time; twice a second, shows the averages in the
# corner. get_video_adapter_name() tells which GPU draws the game: on a
# laptop with two, the fast one or the one built into the processor.
func _count_frame(delta: float) -> void:
	_frames += 1
	_since_stats += delta
	_gpu_time += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
	if _since_stats < STATS_TIME:
		return
	_stats.text = "%s\n%s, %d fps, GPU %.1f ms" % [
		RenderingServer.get_video_adapter_name(),
		Settings.QUALITY_NAMES[Settings.current_quality()],
		roundi(_frames / _since_stats),
		_gpu_time / _frames,
	]
	_stats.reset_size()
	var screen := get_viewport().get_visible_rect().size / scale
	_stats.position = Vector2(MARGIN, screen.y - MARGIN - _stats.size.y)
	_frames = 0
	_since_stats = 0.0
	_gpu_time = 0.0


func _measure_gpu(on: bool) -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), on)
