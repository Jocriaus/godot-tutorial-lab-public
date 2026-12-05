# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved. The zap action fires the lantern at
## the nearest spirit in reach.

## Walking speed, in pixels per second.
const SPEED := 70.0
## How far the lantern's zap reaches, in pixels.
const REACH := 72.0
## How long a zap takes, in seconds: the zap animation's length.
const ZAP_TIME := 0.3
## Where the raised lantern is, from the lantern-bearer's feet.
const LANTERN_AT := Vector2(0, -22)
## Where a spirit's middle is, from the point on the ground under it.
const SPIRIT_MIDDLE := Vector2(0, -12)
const BOLT_SCENE: PackedScene = preload("res://scenes/bolt.tscn")

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"

var _zapping := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]
@onready var _zap_sound: AudioStreamPlayer = $ZapSound


func _physics_process(_delta: float) -> void:
	# A zap roots the lantern-bearer to the spot until it is over.
	if _zapping:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	_play(("walk_" if direction != Vector2.ZERO else "idle_") + facing)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zap") and not _zapping:
		_zap()


## The nearest spirit within REACH, or null if there is none.
func nearest_spirit() -> Spirit:
	var nearest: Spirit = null
	var nearest_distance := REACH
	for node in get_tree().get_nodes_in_group(&"spirits"):
		var spirit := node as Spirit
		var distance := global_position.distance_to(spirit.global_position)
		if distance <= nearest_distance:
			nearest = spirit
			nearest_distance = distance
	return nearest


func _zap() -> void:
	_zapping = true
	var spirit := nearest_spirit()
	if spirit != null:
		facing = _facing_for(spirit.global_position - global_position)
		var bolt := BOLT_SCENE.instantiate() as Bolt
		get_parent().add_child(bolt)
		bolt.strike(global_position + LANTERN_AT, spirit.global_position + SPIRIT_MIDDLE)
		spirit.hit()
	_play("zap_" + facing)
	_zap_sound.play()
	await get_tree().create_timer(ZAP_TIME).timeout
	_zapping = false


func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
