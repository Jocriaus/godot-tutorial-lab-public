# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved. A hit on their hurtbox costs health, and for
## a moment after it nothing can hurt them.

## Emitted when the fighter's health changes, with the new health.
signal health_changed(health: int)
## Emitted when the fighter has no health left, after they have fallen.
signal knocked_out

## Walking speed, in pixels per second.
const SPEED := 80.0
## Seconds after a hit during which nothing hurts.
const UNTOUCHABLE_TIME := 1.0

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

# Seconds of being untouchable left.
var _untouchable := 0.0
# True once the fighter is knocked out.
var _out := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _knocked_out_sound: AudioStreamPlayer = $KnockedOutSound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _out:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)

	# Blink while untouchable.
	_untouchable = maxf(_untouchable - delta, 0.0)
	modulate.a = 0.4 if fmod(_untouchable, 0.2) > 0.1 else 1.0


## True while a hit would do nothing: just after a hit, or once knocked out.
func is_untouchable() -> bool:
	return _untouchable > 0.0 or _out


func _on_hurtbox_hit(damage: int) -> void:
	if is_untouchable():
		return
	Game.set_health(Game.health() - damage)
	health_changed.emit(Game.health())
	if Game.health() > 0:
		_untouchable = UNTOUCHABLE_TIME
		_hurt_sound.play()
	else:
		_fall()


# Plays the knock-out, then says so.
func _fall() -> void:
	_out = true
	modulate.a = 1.0
	_knocked_out_sound.play()
	for layer in _layers:
		layer.play(&"knocked_out")
	await _layers[0].animation_finished
	knocked_out.emit()


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
