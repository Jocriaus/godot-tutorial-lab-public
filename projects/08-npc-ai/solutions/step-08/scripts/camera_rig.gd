# SPDX-License-Identifier: MIT
extends Node3D
## A high camera that follows a target, such as the messenger. The rig sits
## at the target's feet and the Camera3D child hangs above and behind it, so
## turning the rig swings the camera round the target. camera_left and
## camera_right turn it a quarter turn at a time. A house that stands between
## the camera and the target fades until the target is in view again.

## The node to follow.
@export var target: Node3D
## How quickly the rig catches up: higher is snappier.
@export var catch_up := 6.0
## How long a quarter turn takes, in seconds.
@export var turn_time := 0.35
## How see-through a house in the way gets: 0 keeps it solid, 1 hides it.
@export_range(0.0, 1.0) var see_through := 0.7
## How long a house takes to fade out or back in, in seconds.
@export var fade_time := 0.2
## How high above the target's feet the camera must see: the top of its head.
## Anything lower, such as a hedge, never hides the target, so never fades.
@export var aim_height := 1.4

# The turn the rig is heading for, in degrees about Y.
var _yaw := 0.0
var _turn: Tween
# The bodies faded now, each with its fade.
var _faded: Dictionary[CollisionObject3D, Fade] = {}

@onready var _camera: Camera3D = $Camera


func _ready() -> void:
	_yaw = rotation_degrees.y
	if target != null:
		global_position = target.global_position


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	global_position = global_position.lerp(target.global_position, minf(1.0, catch_up * delta))
	var in_the_way := _bodies_between(_camera.global_position,
			target.global_position + Vector3.UP * aim_height)
	for body in in_the_way:
		if not _faded.has(body):
			_faded[body] = Fade.new(body)
	# Each fade moves toward 1 while its body is in the way, back toward 0
	# once it is not, and ends at 0.
	for body: CollisionObject3D in _faded.keys():
		var fade := _faded[body]
		fade.amount = move_toward(fade.amount, 1.0 if body in in_the_way else 0.0,
				delta / fade_time)
		if fade.amount == 0.0:
			fade.restore()
			_faded.erase(body)
		else:
			fade.set_alpha(1.0 - fade.amount * see_through)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera_left"):
		turn(-1)
	elif event.is_action_pressed(&"camera_right"):
		turn(1)


## Turns the camera by this many quarter turns: negative to the left, so the
## camera moves to its left round the target. A second press while turning
## adds to the turn.
func turn(quarters: int) -> void:
	_yaw += 90.0 * quarters
	if _turn != null:
		_turn.kill()
	_turn = create_tween()
	_turn.tween_property(self, "rotation_degrees:y", _yaw, turn_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# The bodies on layer 1 (world) that the line from one point to the other
# passes through, nearest first. Each ray stops at the first body it hits, so
# the next one leaves the bodies already found out.
func _bodies_between(from: Vector3, to: Vector3) -> Array[CollisionObject3D]:
	var found: Array[CollisionObject3D] = []
	var skip: Array[RID] = []
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var space := get_world_3d().direct_space_state
	for i in 4:
		query.exclude = skip
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			break
		found.append(hit["collider"] as CollisionObject3D)
		skip.append(hit["rid"] as RID)
	return found


# A body fading out or back in. Every house shares its materials with the
# other houses, so the fade gives each of the body's meshes its own
# see-through copy and puts the shared material back at the end.
class Fade:
	## How far the fade has gone: 0 is solid, 1 as see-through as it gets.
	var amount := 0.0
	var _meshes: Array[MeshInstance3D] = []
	var _solid: Array[BaseMaterial3D] = []
	var _clear: Array[BaseMaterial3D] = []

	func _init(body: Node) -> void:
		for node in body.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			var solid := mesh.material_override as BaseMaterial3D
			if solid == null:
				continue
			var clear := solid.duplicate() as BaseMaterial3D
			clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			mesh.material_override = clear
			_meshes.append(mesh)
			_solid.append(solid)
			_clear.append(clear)

	## Shows every mesh with this share of its own alpha: 1 is solid.
	func set_alpha(alpha: float) -> void:
		for i in _clear.size():
			_clear[i].albedo_color.a = _solid[i].albedo_color.a * alpha

	## Puts every mesh's own material back.
	func restore() -> void:
		for i in _meshes.size():
			_meshes[i].material_override = _solid[i]
