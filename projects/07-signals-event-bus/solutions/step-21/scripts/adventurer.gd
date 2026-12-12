# SPDX-License-Identifier: MIT
class_name Adventurer
extends CharacterBody2D
## The player's adventurer, seen from above. They walk in any direction,
## face the way they last walked, in one of four facings, and swing their
## sword that way. A hit on their hurtbox costs health, and for a moment
## after it nothing can hurt them.

## Emitted whenever their health changes, with the health and the most it can
## be, both in half hearts.
signal health_changed(health: int, most: int)
## Emitted once, when their health reaches zero.
signal died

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
## Seconds after a hit during which nothing can hurt them, and how many times
## they blink in it.
const SAFE_TIME := 1.0
const BLINKS := 5

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

# True while the sword is swinging: the adventurer stands still.
var _swinging := false
# True while the hurt plays: they stand still too.
var _hurting := false
# True from a hit until they stop blinking, and for good once they fall.
var _safe := false

@onready var _doll: Node2D = $Doll
@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Tunic, $Doll/Hair, $Doll/Sword]
@onready var _swing_box: Area2D = $SwingBox
@onready var _swing_sound: AudioStreamPlayer2D = $SwingSound
@onready var _hurt_shape: CollisionShape2D = $Hurtbox/Shape
@onready var _hurt_sound: AudioStreamPlayer2D = $HurtSound


func _physics_process(_delta: float) -> void:
	if _swinging or _hurting:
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


# Connected in the Signals dock: Hurtbox's hit. The adventurer never learns
# what hit them, only how hard; and they never tell the hearts. They say what
# happened, and whoever listens shows it. The health lives in Game, so a save
# keeps it.
func _on_hurtbox_hit(damage: int) -> void:
	# Two things can hit in the same physics frame: the first one counts.
	if _safe:
		return
	_safe = true
	Game.set_health(Game.health() - damage)
	health_changed.emit(Game.health(), Game.MOST_HEALTH)
	_hurt_sound.play()
	_play("hurt_" + facing)
	if Game.health() == 0:
		# Out of hearts: they stay down, and stay safe.
		set_physics_process(false)
		died.emit()
		return
	_recover()


# Stands still while the hurt plays, then blinks until SAFE_TIME is up. The
# hurtbox's shape is off meanwhile: switched back on, it counts as coming in
# to every area still touching it, so spikes that are still up hit again.
func _recover() -> void:
	_hurting = true
	# Deferred: the hit came while physics was reporting a touch.
	_hurt_shape.set_deferred(&"disabled", true)
	var blink := create_tween().set_loops(BLINKS)
	blink.tween_property(_doll, ^"modulate:a", 0.25, SAFE_TIME / BLINKS / 2.0)
	blink.tween_property(_doll, ^"modulate:a", 1.0, SAFE_TIME / BLINKS / 2.0)
	await _layers[0].animation_finished
	_hurting = false
	await blink.finished
	_safe = false
	_hurt_shape.set_deferred(&"disabled", false)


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
