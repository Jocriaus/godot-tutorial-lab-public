# SPDX-License-Identifier: MIT
extends Node3D
## A test bench for the physics engine: ten crates, one on another. It shows
## which engine is running, how long the stack takes to fall asleep, and how
## high the top crate ends up. Run it under each engine and compare. Accept
## (Enter, or A) stacks the crates again.

## The top crate's height as placed: nine crates of 1 m under it, and half
## of itself.
const TOP_START := 9.5

var _time := 0.0
# How long the stack took to fall asleep, in seconds, or -1 until it has.
var _asleep_after := -1.0

@onready var _crates: Array[Node] = $Stack.get_children()
@onready var _readout: Label = $Hud/Panel/Readout


func _physics_process(delta: float) -> void:
	if _asleep_after < 0.0:
		_time += delta
		if _all_asleep():
			_asleep_after = _time
	_show()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept"):
		get_tree().reload_current_scene()


func _all_asleep() -> bool:
	for crate: RigidBody3D in _crates:
		if not crate.sleeping:
			return false
	return true


func _show() -> void:
	var engine: String = ProjectSettings.get_setting("physics/3d/physics_engine")
	var sleep := "Settling... %.2f s" % _time
	if _asleep_after >= 0.0:
		sleep = "All asleep after %.2f s" % _asleep_after
	var top := (_crates[-1] as Node3D).global_position.y
	_readout.text = "%s
%s
Top crate %.3f m (placed %.1f)" % [engine, sleep, top, TOP_START]
