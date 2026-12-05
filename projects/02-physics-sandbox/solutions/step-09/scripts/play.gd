# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It counts the shots, shows them and the power on the HUD,
## and points the camera at each ball in flight, then back at the cart.

var shots := 0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	_hud.show_shots(shots)


func _on_launched(ball: Ball) -> void:
	shots += 1
	_hud.show_shots(shots)
	_camera.target = ball


func _on_shot_over() -> void:
	_camera.target = _cart
