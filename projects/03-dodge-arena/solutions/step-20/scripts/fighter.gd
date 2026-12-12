# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved. A hit on their hurtbox costs health, and for
## a moment after it nothing can hurt them. dodge is a short dash that shots
## pass through, and swing knocks back the shots in front of them and
## breaks pots.

## Emitted when the fighter's health changes, with the new health.
signal health_changed(health: int)
## Emitted when a hit lands, before health_changed.
signal hurt
## Emitted when the fighter has no health left, after they have fallen.
signal knocked_out
## Emitted when a dodge starts (false) and when the next one is ready (true).
signal dodge_ready_changed(ready: bool)
## Emitted when the swing knocks a shot back.
signal deflected

const EFFECT := preload("res://scenes/effect.tscn")

## Walking speed, in pixels per second.
const SPEED := 80.0
## Seconds after a hit during which nothing hurts.
const UNTOUCHABLE_TIME := 1.0
## The dash: its speed in pixels per second, and how long it lasts.
const DODGE_SPEED := 220.0
const DODGE_TIME := 0.2
## Seconds from the start of a dodge during which shots pass through.
const DODGE_SAFE_TIME := 0.25
## Seconds from the start of a dodge until the next one.
const DODGE_COOLDOWN := 0.5
## The swing: how long it lasts, how long of that its hitbox is on, and how
## far in front of the fighter the hitbox's middle is, in pixels.
const SWING_TIME := 0.3
const SWING_HIT_TIME := 0.12
const SWING_REACH := 11.0
## The shadow's regions in arena_shadows.png: standing, and in the air.
const SHADOW_GROUND := Rect2(32, 0, 32, 16)
const SHADOW_AIR := Rect2(96, 0, 32, 16)

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

# Seconds of being untouchable left.
var _untouchable := 0.0
# True once the fighter is knocked out.
var _out := false
# The dash's direction, and the seconds of it, of safety and of cooldown left.
var _dodge_direction := Vector2.ZERO
var _dodge_left := 0.0
var _safe_left := 0.0
var _cooldown_left := 0.0
# The last way the fighter moved, one of eight directions: where a swing
# reaches and where it sends a shot.
var _aim := Vector2.DOWN
# Seconds of the swing and of its hitbox left.
var _swing_left := 0.0
var _swing_hit_left := 0.0

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]
@onready var _shadow: Sprite2D = $Shadow
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _swing_box: Area2D = $SwingBox
@onready var _dodge_sound: AudioStreamPlayer = $DodgeSound
@onready var _deflect_sound: AudioStreamPlayer = $DeflectSound
@onready var _heal_sound: AudioStreamPlayer = $HealSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _knocked_out_sound: AudioStreamPlayer = $KnockedOutSound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_swing_box.area_entered.connect(_on_swing_box_area_entered)
	_swing_box.body_entered.connect(_on_swing_box_body_entered)


func _physics_process(delta: float) -> void:
	if _out:
		return
	_count_down(delta)
	# Blink while untouchable. This comes before the returns below, so the
	# fighter blinks while dashing or swinging too.
	modulate.a = 0.4 if fmod(_untouchable, 0.2) > 0.1 else 1.0
	if _dodge_left > 0.0:
		# Mid-dash: the fighter can't steer.
		velocity = _dodge_direction * DODGE_SPEED
		move_and_slide()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"dodge") and _cooldown_left == 0.0:
		_start_dodge(direction)
		return
	velocity = direction * SPEED
	move_and_slide()

	if _swing_left > 0.0:
		# Mid-swing: the fighter can walk, but keeps facing the swing.
		return
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		# The nearest of the eight directions, 45 degrees apart.
		_aim = Vector2.from_angle(snappedf(direction.angle(), TAU / 8.0))
	if Input.is_action_just_pressed(&"swing"):
		_start_swing()
		return
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


## Gives health back, up to full.
func heal(amount: int) -> void:
	Game.set_health(Game.health() + amount)
	health_changed.emit(Game.health())
	_heal_sound.play()


## True while a hit would do nothing: just after a hit, or once knocked out.
func is_untouchable() -> bool:
	return _untouchable > 0.0 or _out


# Runs the timers down, and ends what each one times.
func _count_down(delta: float) -> void:
	_untouchable = maxf(_untouchable - delta, 0.0)
	if _dodge_left > 0.0:
		_dodge_left = maxf(_dodge_left - delta, 0.0)
		if _dodge_left == 0.0:
			_shadow.region_rect = SHADOW_GROUND
	if _safe_left > 0.0:
		_safe_left = maxf(_safe_left - delta, 0.0)
		if _safe_left == 0.0:
			_hurtbox.set_deferred(&"monitorable", true)
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		if _cooldown_left == 0.0:
			dodge_ready_changed.emit(true)
	_swing_left = maxf(_swing_left - delta, 0.0)
	if _swing_hit_left > 0.0:
		_swing_hit_left = maxf(_swing_hit_left - delta, 0.0)
		if _swing_hit_left == 0.0:
			_swing_box.set_deferred(&"monitoring", false)


# Dashes the way the fighter is moving, or the way they face if they stand.
func _start_dodge(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		direction = _vector_for(facing)
	else:
		facing = _facing_for(direction)
	# A dodge cuts a swing short.
	_swing_left = 0.0
	_dodge_direction = direction.normalized()
	_dodge_left = DODGE_TIME
	_safe_left = DODGE_SAFE_TIME
	_cooldown_left = DODGE_COOLDOWN
	# Godot refuses to change an area inside a physics signal, such as a
	# shot's area_entered; set_deferred changes it at the end of the frame,
	# so this works wherever it is called from.
	_hurtbox.set_deferred(&"monitorable", false)
	dodge_ready_changed.emit(false)
	_shadow.region_rect = SHADOW_AIR
	_dodge_sound.play()
	for layer in _layers:
		layer.play("dodge_" + facing)
	var dust := EFFECT.instantiate() as Effect
	dust.position = position
	get_parent().add_child(dust)
	dust.start(&"dust")


# Swings the bat: the hitbox goes in front of the fighter, the way they
# aim, and looks for shots for a moment.
func _start_swing() -> void:
	_swing_left = SWING_TIME
	_swing_hit_left = SWING_HIT_TIME
	_swing_box.position = Vector2(0, -3) + _aim * SWING_REACH
	_swing_box.rotation = _aim.angle()
	_swing_box.set_deferred(&"monitoring", true)
	for layer in _layers:
		layer.play("swing_" + facing)


# The swing's hitbox masks enemy_shot, so every area it finds is a shot.
func _on_swing_box_area_entered(area: Area2D) -> void:
	if area is Shot:
		(area as Shot).knock_back(_aim)
		_deflect_sound.play()
		deflected.emit()


# It masks props too, so every body it finds is a pot.
func _on_swing_box_body_entered(body: Node2D) -> void:
	if body is Breakable:
		(body as Breakable).take_hit(1)


func _on_hurtbox_hit(damage: int) -> void:
	if is_untouchable():
		return
	Game.set_health(Game.health() - damage)
	hurt.emit()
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


func _vector_for(way: String) -> Vector2:
	match way:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
