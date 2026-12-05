# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It adds the level chosen in the level select (Game.current)
## and gives the cart the level's balls, counts the shots against the level's
## limit, shows them, the ball in the cup and the power on the HUD, and points
## the camera at each ball in flight. The camera action switches to the
## level's tower view and back.
##
## Once every target is down it saves the clear and opens the end screen, with
## the stars earned and Next. When the last shot is over with a target still
## up, it waits for the yard to stop moving, then opens it with Retry.

## The longest the yard may keep moving after the last shot, in seconds.
const SETTLE_TIME := 5.0
const STAR_ROW: PackedScene = preload("res://scenes/star_row.tscn")

var shots := 0

# The level being played: its scene, shot limit and par.
var _info: LevelInfo
# Set once every target is down.
var _cleared := false
# Counts down while the yard settles after the last shot; below 0 otherwise.
var _settle_left := -1.0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _clear_sound: AudioStreamPlayer = $ClearSound
@onready var _out_of_shots_sound: AudioStreamPlayer = $OutOfShotsSound


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	_info = Game.level()
	var level := _info.scene.instantiate() as Level
	add_child(level)
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	_cart.ammo_changed.connect(_on_ammo_changed)
	_cart.use_ammo(level.ammo)
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		target.knocked_down.connect(_on_target_down)
	_end_screen.next_pressed.connect(_on_next_pressed)
	_hud.show_shots(shots, _info.shots)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera"):
		_toggle_tower_view()


# After the last shot: once every body is asleep, or SETTLE_TIME is up, a
# target still standing means the level is lost. The pause menu stops the
# count, as it stops all of the game's physics.
func _physics_process(delta: float) -> void:
	if _settle_left < 0.0:
		return
	_settle_left -= delta
	if _settle_left <= 0.0 or _all_asleep():
		_settle_left = -1.0
		_out_of_shots()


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
	_hud.show_shots(shots, _info.shots)
	_camera.target = ball
	_cart.out_of_balls = shots == _info.shots


func _on_shot_over() -> void:
	_camera.target = _cart
	if shots == _info.shots and not _cleared:
		_settle_left = SETTLE_TIME


func _on_ammo_changed(ball: Ball) -> void:
	_hud.show_ammo(ball.icon)


func _on_target_down() -> void:
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		if not target.is_down:
			return
	_clear()


# Records and saves the clear, then shows the stars and the way on: Next, or
# after the last level only Title.
func _clear() -> void:
	_cleared = true
	_settle_left = -1.0
	Game.record_clear(Game.current, shots)
	Saves.save_run()
	var stars := STAR_ROW.instantiate() as StarRow
	stars.show_stars(_info.stars(shots))
	var message := "Shots %d, par %d, best %d." % [shots, _info.par, Game.best_shots(Game.current)]
	_clear_sound.play()
	if Game.current == Game.levels.size():
		_end_screen.open("Workshop complete", "Every level is clear. " + message, "", stars)
	else:
		_end_screen.open("Level clear", message, "Next", stars)


func _out_of_shots() -> void:
	_out_of_shots_sound.play()
	_end_screen.open("Out of shots", "A target is still standing.", "Retry")


# A thrown ball, a crate or a target still moving is awake; the physics
# engine puts each body to sleep once it has come to rest.
func _all_asleep() -> bool:
	for body: RigidBody3D in find_children("*", "RigidBody3D", true, false):
		if not body.sleeping:
			return false
	return true


# Next after a clear moves on a level; Retry doesn't. Either way the play
# scene starts again, and plays Game.current.
func _on_next_pressed() -> void:
	if _cleared:
		Game.current += 1
	get_tree().reload_current_scene()
