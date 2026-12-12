# SPDX-License-Identifier: MIT
class_name Adventurer
extends CharacterBody2D
## The player's adventurer, seen from above. They walk in any direction,
## face the way they last walked, in one of four facings, and swing their
## sword that way.

## Walking speed, in pixels a second.
const SPEED := 70.0
## How far the sword's reach is from the middle of the adventurer, in pixels,
## and how much a hit takes.
const SWING_REACH := 12.0
const SWING_DAMAGE := 1
## Each facing as a direction.
const AIM: Dictionary[String, Vector2] = {
	"down": Vector2.DOWN, "up": Vector2.UP, "right": Vector2.RIGHT, "left": Vector2.LEFT,
}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

# True while the sword is swinging: the adventurer stands still.
var _swinging := false

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Tunic, $Doll/Hair, $Doll/Sword]
@onready var _swing_box: Area2D = $SwingBox
@onready var _swing_sound: AudioStreamPlayer2D = $SwingSound


func _physics_process(_delta: float) -> void:
	if _swinging:
		return
	if Input.is_action_just_pressed(&"attack"):
		_swing()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


# A coroutine, as the chest's opening is: the sword's reach goes in front of
# the adventurer and watches for hurtboxes until the swing has played.
func _swing() -> void:
	_swinging = true
	_swing_box.position = Vector2(0, -6) + AIM[facing] * SWING_REACH
	_swing_box.monitoring = true
	_play("attack_" + facing)
	_swing_sound.play()
	await _layers[0].animation_finished
	_swing_box.monitoring = false
	_swinging = false


# Connected in the Signals dock: SwingBox's area_entered. The sword hits
# whatever hurtbox it touches; what the hit does is up to the hurtbox's owner.
func _on_swing_box_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(SWING_DAMAGE)


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# four pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
