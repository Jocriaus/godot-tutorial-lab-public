# SPDX-License-Identifier: MIT
extends MeshInstance3D
## A blur over the whole view, sharp round `target` and softer the farther
## a block is in front of it or behind it: depth of field, which
## Compatibility doesn't draw for the camera. The shader does the blurring;
## this keeps it focused on the target.

## What the blur keeps sharp.
@export var target: Node3D

@onready var _material := material_override as ShaderMaterial


func _process(_delta: float) -> void:
	if target != null:
		_material.set_shader_parameter(&"focus", target.global_position)
