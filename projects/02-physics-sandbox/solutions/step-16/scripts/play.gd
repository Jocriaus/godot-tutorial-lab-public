# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It adds the level chosen in the level select (Game.current)
## and gives the cart the level's balls, counts the shots, shows them, the
## ball in the cup and the power on the HUD, points the camera at each ball in
## flight, and once every target is down records the clear and says "Level
## clear". The camera action switches to the level's tower view and back.

var shots := 0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	var level := Game.level().scene.instantiate() as Level
	add_child(level)
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	_cart.ammo_changed.connect(_on_ammo_changed)
	_cart.use_ammo(level.ammo)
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


func _on_ammo_changed(ball: Ball) -> void:
	_hud.show_ammo(ball.icon)


func _on_target_down() -> void:
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		if not target.is_down:
			return
	Game.record_clear(Game.current, shots)
	_hud.show_banner("Level clear")
