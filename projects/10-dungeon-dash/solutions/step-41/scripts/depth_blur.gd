# SPDX-License-Identifier: MIT
class_name DepthBlur
extends MeshInstance3D
## A blur over the whole view, sharp round `target` and softer the farther
## a block is in front of it or behind it: depth of field, which
## Compatibility doesn't draw for the camera. The shader does the blurring;
## this keeps it focused on the target, or while two play on the middle of
## the two, with a sharp band wide enough to hold both.

## What the blur keeps sharp.
@export var target: Node3D
## Metres in front of and behind the target that stay sharp.
@export var sharp := 2.0

## The second hero while two play, or null.
var partner: Node3D = null

@onready var _material := material_override as ShaderMaterial


func _process(_delta: float) -> void:
	if target == null:
		return
	var focus := target.global_position
	var band := sharp
	if partner != null:
		focus = (focus + partner.global_position) / 2.0
		# Each hero is half the gap between them from the middle, measured
		# along the ground the way the camera looks, as the shader measures.
		var ahead := -global_basis.z
		ahead = Vector3(ahead.x, 0.0, ahead.z).normalized()
		band += absf((partner.global_position - target.global_position).dot(ahead)) / 2.0
	_material.set_shader_parameter(&"focus", focus)
	_material.set_shader_parameter(&"sharp", band)
