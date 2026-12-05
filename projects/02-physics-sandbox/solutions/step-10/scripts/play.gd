# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It adds the level, counts the shots, shows them and the
## power on the HUD, points the camera at each ball in flight, and says
## "Level clear" once every target is down. The camera action switches to the
## level's tower view and back.

## The level to play.
@export var level_scene: PackedScene

var shots := 0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	add_child(level_scene.instantiate())
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		target.knocked_down.connect(_on_target_down)
	_hud.show_shots(shots)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera"):
		_toggle_tower_view()


# The level's tower camera is in the group tower_view, so this scene finds it
# without knowing where the level keeps it.
func _toggle_tower_view() -> void:
	var tower := get_tree().get_first_node_in_group(&"tower_view") as Camera3D
	if tower == null:
		return
	if tower.current:
		_camera.make_current()
	else:
		tower.make_current()


func _on_launched(ball: Ball) -> void:
	shots += 1
	_hud.show_shots(shots)
	_camera.target = ball


func _on_shot_over() -> void:
	_camera.target = _cart


func _on_target_down() -> void:
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		if not target.is_down:
			return
	_hud.show_banner("Level clear")
